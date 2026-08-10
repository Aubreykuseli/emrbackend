import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/providers/user_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

// FIX: replaced local hard-coded role list with the shared canonical list
// from role_constants.dart so UI always stays in sync with the backend.
// "Create user" dropdown uses canonicalRoles (22 MD roles).
// User-list filter dropdown uses allRoles (canonical + legacy DB values).
final List<String> _userRoles = List<String>.from(UserRoles.allRoles);

final List<SelectOption<String>> _roleOptions = _userRoles
    .map((role) => SelectOption<String>(id: role, label: UserRoles.label(role)))
    .toList();

// Alias kept so the rest of the file compiles without touching call-sites.
String _prettyRole(String role) => UserRoles.label(role);

// FIX: was a private instance method on _UsersScreenState
// (_showTempPasswordFallbackDialog), which meant _UserFormDialogState —
// a separate State class further down this file, used for both the
// create/edit user dialog and the reset-password dialog nested inside
// it — couldn't call it (Dart privacy is per-library, but an unqualified
// call to a private method still resolves against `this`, and the two
// State classes are different `this`s). Pulled out to a top-level
// function taking context/ref explicitly so both classes can call it.
Future<void> showTempPasswordFallbackDialog(
  BuildContext context,
  WidgetRef ref, {
  required String email,
  String? tempPassword,
  String? titleKey,
  String? bodyKey,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      title: Row(
        children: [
          const Icon(Icons.warning_rounded, color: AppTheme.warning, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(AppStrings.t(ref, titleKey ?? 'welcomeEmailFailedTitle'))),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.t(ref, bodyKey ?? 'welcomeEmailFailedBody'),
            style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted, height: 1.5),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.canvas,
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(email, style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted)),
                const SizedBox(height: 4),
                SelectableText(
                  tempPassword ?? '—',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (tempPassword != null)
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: tempPassword));
              AppAlert.info(context, AppStrings.t(ref, 'copiedToClipboard'));
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'copyPasswordButton')),
          ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
          ),
          child: Text(AppStrings.t(ref, 'closeButton')),
        ),
      ],
    ),
  );
}

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  late ScrollController _scrollController;
  int _currentPage = 1;
  final int _pageSize = 20;
  String? _selectedRoleFilter;
  bool? _activeOnlyFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  bool _bulkActionInProgress = false;
  Timer? _debounce;
  final Map<String, String> _departmentNamesById = {};
  final Set<String> _selectedUserIds = {};

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // FIX (RBAC audit): screen-level guard, matching the backend's
      // canListUsers role set (GET /api/admin/users authorize() list).
      // Someone who reaches this screen via a deep link / restored route
      // rather than the (correctly hidden) nav item shouldn't even fire
      // the request — the backend would 403 it regardless, but this
      // avoids a wasted call and an unexplained blank/error list. The
      // build() method below renders AccessDeniedView instead of the
      // real screen content in that case.
      final role = ref.read(authProvider).user?.role;
      if (!RolePermissions.canListUsers(role)) {
        return;
      }
      ref
          .read(userProvider.notifier)
          .searchUsers(page: _currentPage, limit: _pageSize);
      _loadDepartments();
    });
    _searchController.addListener(() {
      setState(() {});
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        setState(() => _currentPage = 1);
        ref
            .read(userProvider.notifier)
            .searchUsers(
              query: _searchController.text.trim(),
              page: 1,
              limit: _pageSize,
              orderBy: _sortField,
              orderDir: _sortAscending ? 'asc' : 'desc',
              role: _selectedRoleFilter,
              isActive: _activeOnlyFilter,
            );
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // FIX: removed local substring-matching _matchesRole helper.
  // Using exact role checks via shared RolePermissions helpers:
  //   create/assign-role/edit/delete user → super_admin AND system_admin.
  bool _canCreate(UserModel? user) => RolePermissions.canCreateUser(user?.role);
  bool _canEdit(UserModel? user)   => RolePermissions.canEditUser(user?.role);
  bool _canDelete(UserModel? user) => RolePermissions.canDeactivateUser(user?.role);

  Future<void> _loadDepartments() async {
    try {
      final departments = await fetchDepartments(
          ref.read(apiClientProvider), '');
      setState(() {
        _departmentNamesById
          ..clear()
          ..addEntries(departments.map(
            (opt) => MapEntry(opt.id, opt.label),
          ));
      });
    } catch (_) {
      // ignore errors here; department names are optional for display.
    }
  }

  String _departmentLabel(String? department) {
    if (department == null || department.isEmpty) return '—';
    return _departmentNamesById[department] ?? department;
  }

  Future<void> _refresh() async {
    _selectedUserIds.clear();
    await ref
        .read(userProvider.notifier)
        .searchUsers(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          role: _selectedRoleFilter,
          isActive: _activeOnlyFilter,
        );
  }

  void _toggleSelectAll(List<UserModel> users) {
    final allVisibleIds = users.map((user) => user.id).toSet();
    if (_selectedUserIds.containsAll(allVisibleIds) && allVisibleIds.isNotEmpty) {
      _selectedUserIds.removeAll(allVisibleIds);
    } else {
      _selectedUserIds.addAll(allVisibleIds);
    }
    setState(() {});
  }

  void _toggleUserSelection(String userId) {
    if (_selectedUserIds.contains(userId)) {
      _selectedUserIds.remove(userId);
    } else {
      _selectedUserIds.add(userId);
    }
    setState(() {});
  }

  Future<void> _setSelectedUsersActive(bool active) async {
    if (_selectedUserIds.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(active ? AppStrings.t(ref, 'activateUsersQuestion') : AppStrings.t(ref, 'deactivateUsersQuestion')),
          content: Text(
            active
                ? AppStrings.t(ref, 'confirmActivateUsersTemplate').replaceFirst('{n}', '${_selectedUserIds.length}')
                : AppStrings.t(ref, 'confirmDeactivateUsersTemplate').replaceFirst('{n}', '${_selectedUserIds.length}'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppStrings.t(ref, 'confirmWord')),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() => _bulkActionInProgress = true);
    final results = <bool>[];
    for (final id in _selectedUserIds) {
      final success = await ref.read(userProvider.notifier).updateUser(
            id,
            isActive: active,
          );
      results.add(success);
    }
    await _refresh();
    setState(() => _bulkActionInProgress = false);

    if (results.every((it) => it)) {
      AppAlert.success(
        context,
        active ? AppStrings.t(ref, 'usersActivatedSuccess') : AppStrings.t(ref, 'usersDeactivatedSuccess'),
      );
    } else {
      AppAlert.error(
        context,
        AppStrings.t(ref, 'someUsersCouldNotBeUpdated'),
        title: AppStrings.t(ref, 'updateFailedTitle'),
      );
    }
  }

  Future<void> _deleteSelectedUsers() async {
    if (_selectedUserIds.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'deleteSelectedUsersQuestion')),
          content: Text(
            AppStrings.t(ref, 'permanentlyDeleteUsersTemplate').replaceFirst('{n}', '${_selectedUserIds.length}'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppStrings.t(ref, 'deleteWord')),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _bulkActionInProgress = true);
    final results = <bool>[];
    for (final id in _selectedUserIds) {
      final success = await ref.read(userProvider.notifier).deleteUser(id);
      results.add(success);
    }
    await _refresh();
    setState(() => _bulkActionInProgress = false);

    if (results.every((it) => it)) {
      AppAlert.success(context, AppStrings.t(ref, 'selectedUsersDeletedSuccess'));
    } else {
      AppAlert.error(context, AppStrings.t(ref, 'someUsersCouldNotBeDeleted'));
    }
  }

  void _search() {
    setState(() => _currentPage = 1);
    ref
        .read(userProvider.notifier)
        .searchUsers(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          role: _selectedRoleFilter,
          isActive: _activeOnlyFilter,
        );
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedRoleFilter = null;
      _activeOnlyFilter = null;
      _sortField = 'created_at';
      _sortAscending = false;
      _currentPage = 1;
    });
    _search();
  }

  Future<void> _confirmDelete(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 34,
                        width: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.errorMuted,
                          borderRadius: BorderRadius.circular(0),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppTheme.error,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.t(ref, 'deleteUserTitle'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.t(ref, 'deleteUserConfirmTemplate').replaceFirst('{name}', user.fullName),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(AppStrings.t(ref, 'cancel')),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.error,
                          foregroundColor: AppTheme.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(AppStrings.t(ref, 'deleteWord')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      final success = await ref.read(userProvider.notifier).deleteUser(user.id);
      if (!mounted) return;
      if (success) {
        AppAlert.success(context, AppStrings.t(ref, 'userDeletedSuccessfully'));
      } else {
        final error = ref.read(userProvider).error;
        AppAlert.error(
          context,
          error ?? AppStrings.t(ref, 'unableToDeleteUser'),
          title: AppStrings.t(ref, 'deleteFailedTitle'),
        );
      }
    }
  }

  Future<void> _showUserDetails(UserModel user) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        final screenHeight = MediaQuery.of(context).size.height;
        final dialogHeight = (screenHeight - 48).clamp(280.0, 480.0);
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(
              height: dialogHeight,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryMuted,
                            borderRadius: BorderRadius.circular(0),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                user.email,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppTheme.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        _StatusBadge(active: user.active),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => Navigator.of(context).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _detailRow(AppStrings.t(ref, 'roleLabel'), _prettyRole(user.role)),
                            _detailRow(AppStrings.t(ref, 'departmentLabel'), _departmentLabel(user.department)),
                            _detailRow(AppStrings.t(ref, 'phoneNumber'), user.phone ?? AppStrings.t(ref, 'unknownStatus')),
                            _detailRow(AppStrings.t(ref, 'staffIdLabel'), user.staffId ?? AppStrings.t(ref, 'unknownStatus')),
                            _detailRow(
                              AppStrings.t(ref, 'licenseNumberLabel'),
                              user.licenseNumber ?? AppStrings.t(ref, 'unknownStatus'),
                            ),
                            _detailRow(AppStrings.t(ref, 'statusLabel'), user.active ? AppStrings.t(ref, 'activeLabel') : AppStrings.t(ref, 'inactiveLabel')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(AppStrings.t(ref, 'closeButton')),
                        ),
                        if (_canEdit(ref.read(authProvider).user)) ...[
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _showUserForm(user: user);
                            },
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: Text(AppStrings.t(ref, 'editUserTitle')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(0),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.inkMuted,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value.isNotEmpty ? value : '—',
              style: const TextStyle(fontSize: 13, color: AppTheme.ink),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUserForm({UserModel? user, String? departmentName}) async {
    final result = await showDialog<_UserFormSaveResult>(
      context: context,
      builder: (context) => _UserFormDialog(
        user: user,
        departmentName: departmentName,
      ),
    );
    if (result == null || !mounted) return;

    await _refresh();

    if (!result.isNew) {
      AppAlert.success(context, AppStrings.t(ref, 'userUpdatedSuccessfully'));
      return;
    }

    final createResult = result.createResult;
    if (createResult != null && !createResult.emailSent) {
      // Welcome email failed to send — fall back to showing the admin the
      // temporary password so they can hand it to the user another way.
      await showTempPasswordFallbackDialog(
        context,
        ref,
        email: createResult.user.email,
        tempPassword: createResult.tempPassword,
      );
    } else {
      AppAlert.success(
        context,
        AppStrings.t(ref, 'userCreatedWelcomeEmailSent'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // FIX (RBAC audit): render an explicit access-denied state instead of
    // the real user-management UI for anyone outside canListUsers, rather
    // than relying only on the nav item being hidden. Kept in build() (not
    // just initState) so this also covers the case where the user's role
    // changes underneath an already-open tab.
    if (!RolePermissions.canListUsers(authState.user?.role)) {
      return const AuthenticatedShell(
        activeNav: 'admin',
        child: AccessDeniedView(
          message: 'You do not have permission to view user accounts. '
              'This area is restricted to system administrators and the '
              'medical director.',
        ),
      );
    }

    final userState = ref.watch(userProvider);
    final users = userState.searchResult?.users ?? [];
    final currentUserId = authState.user?.id;
    final displayUsers = users.where((user) => user.id != currentUserId).toList();
    final totalPages = userState.searchResult?.totalPages ?? 1;
    final total = userState.searchResult?.total ?? 0;
    final displayTotal = currentUserId != null && users.any((user) => user.id == currentUserId)
        ? total - 1
        : total;
    final selectedCount = _selectedUserIds.length;
    final isMobile = MediaQuery.of(context).size.width < 760;

    return AuthenticatedShell(
      activeNav: 'admin',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: AppStrings.t(ref, 'refresh'),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  onPressed: _refresh,
                ),
                const SizedBox(width: 6),
                if (_canCreate(authState.user))
                  ElevatedButton.icon(
                    onPressed: () => _showUserForm(),
                    icon: const Icon(Icons.person_add_rounded, size: 16),
                    label: Text(MediaQuery.of(context).size.width < 760 ? AppStrings.t(ref, 'newLabel') : AppStrings.t(ref, 'newUserButton')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                style: const TextStyle(fontSize: 13.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: AppStrings.t(ref, 'searchUsersHint'),
                                  hintStyle: const TextStyle(fontSize: 13),
                                  prefixIcon: userState.isLoading && _searchController.text.isNotEmpty
                                      ? const Padding(
                                          padding: EdgeInsets.all(11),
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppTheme.primary,
                                            ),
                                          ),
                                        )
                                      : const Icon(Icons.search_rounded, size: 19),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryMuted,
                                                borderRadius: BorderRadius.circular(0),
                                              ),
                                              child: Text(
                                                AppStrings.t(ref, 'liveLabel'),
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.primary,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                              icon: const Icon(
                                                Icons.close_rounded,
                                                size: 17,
                                              ),
                                              onPressed: _clearSearch,
                                            ),
                                          ],
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                ),
                                onSubmitted: (_) => _search(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (selectedCount > 0)
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                        ),
                        color: AppTheme.surface,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.t(ref, 'selectedCountTemplate').replaceFirst('{n}', '$selectedCount'),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: () => _setSelectedUsersActive(true),
                                child: Text(AppStrings.t(ref, 'activateWord')),
                              ),
                              TextButton(
                                onPressed: () => _setSelectedUsersActive(false),
                                child: Text(AppStrings.t(ref, 'deactivateWord')),
                              ),
                              TextButton(
                                onPressed: _deleteSelectedUsers,
                                child: Text(AppStrings.t(ref, 'deleteWord')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Expanded(child: _buildUserTable(displayUsers, selectedCount, authState)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTable(
    List<UserModel> displayUsers,
    int selectedCount,
    AuthState authState,
  ) {
    final userState = ref.watch(userProvider);
    final users = userState.searchResult?.users ?? [];
    final totalPages = userState.searchResult?.totalPages ?? 1;
    final currentUserId = authState.user?.id;
    final displayTotal = currentUserId != null && users.any((user) => user.id == currentUserId)
        ? (userState.searchResult?.total ?? 0) - 1
        : (userState.searchResult?.total ?? 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (userState.isLoading)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else if (users.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    userState.error != null
                        ? Icons.error_outline_rounded
                        : Icons.search_off_rounded,
                    size: 40,
                    color: userState.error != null
                        ? AppTheme.error
                        : AppTheme.inkFaint,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    userState.error != null
                        ? AppStrings.t(ref, 'couldNotLoadUsersTemplate').replaceFirst('{error}', '${userState.error}')
                        : AppStrings.t(ref, 'noUsersFound'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: userState.error != null
                              ? AppTheme.error
                              : null,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (userState.error != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(AppStrings.t(ref, 'retry')),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Scrollbar(
                        controller: _scrollController,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          scrollDirection: Axis.vertical,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SizedBox(
                                width: constraints.maxWidth,
                                child: _UsersTable(
                                  users: displayUsers,
                                  canEdit: _canEdit(authState.user),
                                  canDelete: _canDelete(authState.user),
                                  departmentLabel: _departmentLabel,
                                  selectedUserIds: _selectedUserIds,
                                  onToggleSelection: _toggleUserSelection,
                                  onToggleSelectAll: () => _toggleSelectAll(displayUsers),
                                  onView: _showUserDetails,
                                  onEdit: (u) => _showUserForm(
                                    user: u,
                                    departmentName: _departmentLabel(u.department),
                                  ),
                                  onDelete: _confirmDelete,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        if (users.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  AppStrings.t(ref, 'showingOfUsersTemplate')
                      .replaceFirst('{shown}', '${displayUsers.length}')
                      .replaceFirst('{total}', '$displayTotal'),
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: AppStrings.t(ref, 'previousPageTooltip'),
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: _currentPage > 1 && !userState.isLoading
                        ? () {
                            setState(() => _currentPage -= 1);
                            _refresh();
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  Text(
                    '$_currentPage / $totalPages',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  IconButton(
                    tooltip: AppStrings.t(ref, 'nextPageTooltip'),
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed:
                        _currentPage < totalPages && !userState.isLoading
                        ? () {
                            setState(() => _currentPage += 1);
                            _refresh();
                          }
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

/// A custom, compact, full-width table mirroring the patients table:
/// stretches its columns proportionally to fill the available width while
/// still allowing horizontal scroll on very small screens.
class _UsersTable extends ConsumerWidget {
  final List<UserModel> users;
  final bool canEdit;
  final bool canDelete;
  final String Function(String?) departmentLabel;
  final Set<String> selectedUserIds;
  final ValueChanged<String> onToggleSelection;
  final VoidCallback onToggleSelectAll;
  final ValueChanged<UserModel> onView;
  final ValueChanged<UserModel> onEdit;
  final ValueChanged<UserModel> onDelete;

  const _UsersTable({
    required this.users,
    required this.canEdit,
    required this.canDelete,
    required this.departmentLabel,
    required this.selectedUserIds,
    required this.onToggleSelection,
    required this.onToggleSelectAll,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  static const _flexes = [1, 3, 3, 2, 2, 1, 2];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Expanded(
                flex: _flexes[0],
                child: Checkbox(
                  value: users.isNotEmpty && selectedUserIds.containsAll(users.map((u) => u.id)),
                  tristate: false,
                  onChanged: (_) => onToggleSelectAll(),
                ),
              ),
              _HeaderCell(AppStrings.t(ref, 'emailHeader'), flex: 3),
              _HeaderCell(AppStrings.t(ref, 'nameHeader'), flex: 3),
              _HeaderCell(AppStrings.t(ref, 'roleHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'departmentHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'activeLabel'), flex: 1),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 2, alignEnd: true),
            ],
          ),
        ),
        ...users.asMap().entries.map((entry) {
          final index = entry.key;
          final user = entry.value;
          return Container(
            decoration: BoxDecoration(
              color: index.isEven
                  ? AppTheme.surface
                  : AppTheme.canvas.withOpacity(0.4),
              border: const Border(
                bottom: BorderSide(color: AppTheme.border, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: _flexes[0],
                  child: Checkbox(
                    value: selectedUserIds.contains(user.id),
                    onChanged: (_) => onToggleSelection(user.id),
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Text(
                    user.email,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if ((user.phone ?? '').isNotEmpty)
                        Text(
                          user.phone!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.inkMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: _RoleBadge(role: user.role),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    departmentLabel(user.department),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: _StatusBadge(active: user.active),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(user),
                      ),
                      if (canEdit)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'editUserTooltip'),
                          icon: Icons.edit_outlined,
                          onPressed: () => onEdit(user),
                        ),
                      if (canDelete)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'deleteUserTooltip'),
                          icon: Icons.delete_outline_rounded,
                          color: AppTheme.error,
                          onPressed: () => onDelete(user),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final int flex;
  final bool alignEnd;
  const _HeaderCell(this.label, {required this.flex, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.ink,
        ),
      ),
    );
  }
}

class _RowIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color? color;
  final VoidCallback onPressed;
  const _RowIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 17, color: color ?? AppTheme.inkMuted),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final normalized = role.toLowerCase();
    final isAdmin = normalized.contains('admin') || normalized.contains('director');
    final color = isAdmin ? AppTheme.warning : AppTheme.primary;
    final bg = isAdmin ? AppTheme.warningMuted : AppTheme.primaryMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(0),
      ),
      child: Text(
        _prettyRole(role),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _StatusBadge extends ConsumerWidget {
  final bool active;
  const _StatusBadge({required this.active});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = active ? AppTheme.success : AppTheme.error;
    final bg = active ? const Color(0xFFEAF4ED) : AppTheme.errorMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(0),
      ),
      child: Text(
        active ? AppStrings.t(ref, 'activeLabel') : AppStrings.t(ref, 'inactiveLabel'),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// What the Add/Edit User dialog hands back to its caller on a successful
/// save — enough for [_showUserForm] to tell a new-user creation (which
/// may need to fall back to showing the temp password) apart from a
/// plain edit.
class _UserFormSaveResult {
  final bool isNew;
  final CreateUserResult? createResult;
  const _UserFormSaveResult({required this.isNew, this.createResult});
}

/// Robust, properly-sized Add/Edit User dialog mirroring the patient form
/// dialog's chrome: fixed generous width, header with close button,
/// scrollable body with sectioned fields, footer with cancel/save.
class _UserFormDialog extends ConsumerStatefulWidget {
  final UserModel? user;
  final String? departmentName;
  const _UserFormDialog({this.user, this.departmentName});

  @override
  ConsumerState<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _employeeNoController;
  late final TextEditingController _specializationController;
  late final TextEditingController _licenseNoController;
  String? _role;
  String? _departmentId;
  String? _departmentName;
  bool _isActive = true;
  bool _isSaving = false;
  String? _generalError;

  bool get _isNew => widget.user == null;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _employeeNoController = TextEditingController(text: user?.staffId ?? '');
    _specializationController =
        TextEditingController(text: user?.specialization ?? '');
    _licenseNoController =
        TextEditingController(text: user?.licenseNumber ?? '');
    _role = user?.role;
    _departmentId = user?.department;
    _departmentName = widget.departmentName ?? user?.department;
    _isActive = user?.active ?? true;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _employeeNoController.dispose();
    _specializationController.dispose();
    _licenseNoController.dispose();
    super.dispose();
  }

  void _clearGeneralError() {
    if (_generalError != null) setState(() => _generalError = null);
  }

  Future<void> _handleSave() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    if (_role == null || _role!.isEmpty) {
      setState(() => _generalError = AppStrings.t(ref, 'pleaseSelectRole'));
      return;
    }

    setState(() {
      _generalError = null;
      _isSaving = true;
    });

    final notifier = ref.read(userProvider.notifier);

    if (_isNew) {
      final result = await notifier.createUser(
        email: _emailController.text.trim(),
        fullName: _fullNameController.text.trim(),
        role: _role!,
        departmentId: _departmentId,
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        employeeNo: _employeeNoController.text.trim().isEmpty
            ? null
            : _employeeNoController.text.trim(),
        specialization: _specializationController.text.trim().isEmpty
            ? null
            : _specializationController.text.trim(),
        licenseNo: _licenseNoController.text.trim().isEmpty
            ? null
            : _licenseNoController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isSaving = false);

      if (result != null) {
        Navigator.of(context)
            .pop(_UserFormSaveResult(isNew: true, createResult: result));
      } else {
        final error = ref.read(userProvider).error;
        setState(() => _generalError = error ?? AppStrings.t(ref, 'unableToSaveUser'));
      }
      return;
    }

    final success = await notifier.updateUser(
      widget.user!.id,
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      role: _role,
      departmentId: _departmentId,
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      employeeNo: _employeeNoController.text.trim().isEmpty
          ? null
          : _employeeNoController.text.trim(),
      specialization: _specializationController.text.trim().isEmpty
          ? null
          : _specializationController.text.trim(),
      licenseNo: _licenseNoController.text.trim().isEmpty
          ? null
          : _licenseNoController.text.trim(),
      isActive: _isActive,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop(_UserFormSaveResult(isNew: false));
    } else {
      final error = ref.read(userProvider).error;
      setState(() => _generalError = error ?? AppStrings.t(ref, 'unableToSaveUser'));
    }
  }

  Future<void> _showResetPasswordDialog(UserModel user) async {
    final controller = TextEditingController();
    bool obscure = true;
    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.t(ref, 'resetPasswordTitle'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.t(ref, 'setNewPasswordForTemplate').replaceFirst('{name}', user.fullName),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppTheme.inkMuted),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: controller,
                        obscureText: obscure,
                        style: const TextStyle(fontSize: 13.5),
                        decoration: _decoration(
                          hint: AppStrings.t(ref, 'newPasswordMinHint'),
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppTheme.inkFaint,
                          ),
                        ).copyWith(
                          errorText: error,
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 17,
                              color: AppTheme.inkFaint,
                            ),
                            onPressed: () =>
                                setDialogState(() => obscure = !obscure),
                          ),
                        ),
                        onChanged: (_) {
                          if (error != null) setDialogState(() => error = null);
                        },
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: saving
                                ? null
                                : () => Navigator.of(dialogContext).pop(),
                            child: Text(AppStrings.t(ref, 'cancel')),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: saving
                                ? null
                                : () async {
                                    final value = controller.text.trim();
                                    if (value.length < 8) {
                                      setDialogState(
                                        () => error =
                                            AppStrings.t(ref, 'mustBeAtLeast8Chars'),
                                      );
                                      return;
                                    }
                                    setDialogState(() => saving = true);
                                    final result = await ref
                                        .read(userProvider.notifier)
                                        .resetPassword(user.id, value);
                                    if (!mounted) return;
                                    if (result != null) {
                                      Navigator.of(dialogContext).pop();
                                      if (result.emailSent) {
                                        AppAlert.success(
                                          context,
                                          AppStrings.t(ref, 'passwordResetSuccessfully'),
                                        );
                                      } else {
                                        // FIX (reset-password email bug):
                                        // this branch used to not exist —
                                        // a failed notification email was
                                        // indistinguishable from a
                                        // successful one, so the admin had
                                        // no reason to think anything had
                                        // gone wrong and no way to know to
                                        // tell the user their new password
                                        // manually.
                                        await showTempPasswordFallbackDialog(
                                          context,
                                          ref,
                                          email: user.email,
                                          tempPassword: value,
                                          titleKey: 'resetPasswordEmailFailedTitle',
                                          bodyKey: 'resetPasswordEmailFailedBody',
                                        );
                                      }
                                    } else {
                                      final err =
                                          ref.read(userProvider).error;
                                      setDialogState(() {
                                        saving = false;
                                        error = err ?? AppStrings.t(ref, 'unableToResetPassword');
                                      });
                                    }
                                  },
                            child: saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.white,
                                    ),
                                  )
                                : Text(AppStrings.t(ref, 'resetPasswordTitle')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _decoration({String? hint, Widget? prefixIcon}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppTheme.inkFaint),
      prefixIcon: prefixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(color: AppTheme.error, width: 1.5),
      ),
      filled: true,
      fillColor: AppTheme.white,
      errorStyle: const TextStyle(fontSize: 11),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
          children: required
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppTheme.error),
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    bool required = false,
    String? hint,
    TextInputType? keyboardType,
    Widget? prefixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label, required: required),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          style: const TextStyle(fontSize: 13.5),
          decoration: _decoration(hint: hint, prefixIcon: prefixIcon),
          validator:
              validator ??
              (required
                  ? (v) => (v == null || v.trim().isEmpty) ? AppStrings.t(ref, 'requiredWord') : null
                  : null),
          onChanged: (_) => _clearGeneralError(),
        ),
      ],
    );
  }

  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children) ...[
                child,
                const SizedBox(height: 14),
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: 14),
                Expanded(
                  child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          rows.add(const SizedBox(height: 14));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = screenSize.width < 600 ? screenSize.width - 32 : 560.0;
    final dialogHeight = (screenSize.height - 48).clamp(360.0, 640.0);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogWidth),
        child: SizedBox(
          height: dialogHeight,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isNew ? AppStrings.t(ref, 'newUserButton') : AppStrings.t(ref, 'editUserTitle'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: _isSaving
                          ? null
                          // FIX: this dialog was opened with
                          // showDialog<_UserFormSaveResult>, but this was
                          // popping a bool (`false`) — a type mismatch
                          // Navigator asserts on, so the pop silently
                          // failed and the dialog never closed. pop()
                          // with no argument returns null, which
                          // _showUserForm's `if (result == null) return;`
                          // already treats as "cancelled".
                          : () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_generalError != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.errorMuted,
                              border: Border.all(
                                color: AppTheme.error.withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(0),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppTheme.error,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _generalError!,
                                    style: const TextStyle(
                                      color: AppTheme.error,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        Text(
                          AppStrings.t(ref, 'identityLabel'),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        _grid([
                          _field(
                            label: AppStrings.t(ref, 'fullNameLabel'),
                            controller: _fullNameController,
                            required: true,
                            hint: AppStrings.t(ref, 'egChimwemweBanda'),
                            textCapitalization: TextCapitalization.words,
                          ),
                          _field(
                            label: AppStrings.t(ref, 'email'),
                            controller: _emailController,
                            required: true,
                            hint: 'name@example.com',
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: const Icon(
                              Icons.mail_outline,
                              size: 16,
                              color: AppTheme.inkFaint,
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return AppStrings.t(ref, 'emailIsRequired');
                              }
                              if (!v.contains('@')) return AppStrings.t(ref, 'enterValidEmail');
                              return null;
                            },
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _grid([
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label(AppStrings.t(ref, 'roleLabel'), required: true),
                            SearchableSelectField<String>(
                              label: AppStrings.t(ref, 'roleLabel'),
                              hint: AppStrings.t(ref, 'searchRolePlaceholder'),
                              prefixIcon: Icons.badge_outlined,
                              isRequired: true,
                              requiredMessage: AppStrings.t(ref, 'roleIsRequired'),
                              initialId: _role,
                              initialLabel:
                                  _role != null ? _prettyRole(_role!) : null,
                              initialOptions: _roleOptions,
                              fetchOptions: (query) async {
                                final normalized = query.trim().toLowerCase();
                                return _roleOptions
                                    .where((opt) => opt.label
                                        .toLowerCase()
                                        .contains(normalized) ||
                                        opt.id.toLowerCase().contains(normalized))
                                    .toList();
                              },
                              onSelected: (opt) {
                                setState(() => _role = opt?.id);
                                _clearGeneralError();
                              },
                            ),
                            ],
                          ),
                          _field(
                            label: AppStrings.t(ref, 'phoneNumber'),
                            controller: _phoneController,
                            hint: '+265 …',
                            keyboardType: TextInputType.phone,
                            prefixIcon: const Icon(
                              Icons.call_outlined,
                              size: 16,
                              color: AppTheme.inkFaint,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9+\s-]'),
                              ),
                            ],
                          ),
                        ]),

                        const SizedBox(height: 4),
                        Text(
                          AppStrings.t(ref, 'employmentLabel'),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        _grid([
                          _field(
                            label: AppStrings.t(ref, 'employeeStaffNoLabel'),
                            controller: _employeeNoController,
                            hint: AppStrings.t(ref, 'optionalWord'),
                          ),
                          _field(
                            label: AppStrings.t(ref, 'specializationLabel'),
                            controller: _specializationController,
                            hint: AppStrings.t(ref, 'optionalWord'),
                            textCapitalization: TextCapitalization.words,
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _field(
                          label: AppStrings.t(ref, 'licenseNumberLabel'),
                          controller: _licenseNoController,
                          hint: AppStrings.t(ref, 'optionalForClinicalRolesHint'),
                        ),

                        const SizedBox(height: 18),
                        Text(
                          AppStrings.t(ref, 'assignmentLabel'),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SearchableSelectField<DepartmentLookup>(
                              label: AppStrings.t(ref, 'departmentLabel'),
                              hint: AppStrings.t(ref, 'searchDepartmentPlaceholder'),
                              prefixIcon: Icons.local_hospital_rounded,
                              initialId: _departmentId,
                              initialLabel: _departmentName,
                              fetchOptions: (query) => fetchDepartments(
                                ref.read(apiClientProvider),
                                query,
                              ),
                              onSelected: (opt) {
                                setState(() {
                                  _departmentId = opt?.id;
                                  _departmentName = opt?.label;
                                });
                                _clearGeneralError();
                              },
                            ),
                          ],
                        ),
                        if (!_isNew) ...[
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              AppStrings.t(ref, 'activeUserLabel'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: _isActive,
                            onChanged: (value) =>
                                setState(() => _isActive = value ?? true),
                          ),
                        ],

                        const SizedBox(height: 18),
                        Text(
                          AppStrings.t(ref, 'securityLabel'),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        if (_isNew) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryMuted,
                              border: Border.all(color: AppTheme.primary),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 16,
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppStrings.t(ref, 'autoGeneratedPasswordInfo'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppTheme.inkMuted, height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.canvas,
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 16,
                                  color: AppTheme.inkMuted,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppStrings.t(ref, 'setNewPasswordHint'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppTheme.inkMuted),
                                  ),
                                ),
                                OutlinedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _showResetPasswordDialog(
                                          widget.user!,
                                        ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.primary,
                                    side: const BorderSide(
                                      color: AppTheme.primary,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(0),
                                    ),
                                  ),
                                  child: Text(AppStrings.t(ref, 'resetPasswordTitle')),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSaving
                          ? null
                          // FIX: same type-mismatch bug as the X button
                          // above — was popping a bool into a
                          // showDialog<_UserFormSaveResult> route.
                          : () => Navigator.of(context).pop(),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isSaving ? null : () => _handleSave(),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 11,
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.white,
                              ),
                            )
                          : Text(_isNew ? AppStrings.t(ref, 'createUserTitle') : AppStrings.t(ref, 'saveChangesButton')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Help tip card used inside the collapsable help section
// ─────────────────────────────────────────────────────────────────────────────
class _HelpTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _HelpTip({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260, minWidth: 180),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              borderRadius: BorderRadius.circular(0),
            ),
            child: Icon(icon, size: 14, color: AppTheme.primary),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.inkMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
