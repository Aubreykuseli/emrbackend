import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher_string.dart';
import 'package:mustteach_emr/data/models/auth/user_model.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/data/models/patient_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/patient_provider.dart';
import 'package:mustteach_emr/core/utils/patient_option_labels.dart';
import 'package:mustteach_emr/presentation/screens/patient_form_screen.dart' show displayPatientOptionLabel;
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:dio/dio.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';

/// NOTE ON LOCALIZATION: user-facing strings on this screen should go
/// through `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart)
/// so they have both English and Chichewa translations. The most common
/// strings here (search hint, add/edit toasts, Import/Export/New patient
/// buttons) are already wired up this way — some list/table strings
/// further down still need converting, so please migrate any you touch
/// rather than adding new hardcoded `Text('...')`.
class PatientsScreen extends ConsumerStatefulWidget {
  const PatientsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  late ScrollController _scrollController;
  int _currentPage = 1;
  final int _pageSize = 20;
  String? _selectedCategoryFilter;
  String? _selectedSexFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(patientProvider.notifier)
          .searchPatients(page: _currentPage, limit: _pageSize);
    });
    _searchController.addListener(() {
      setState(() {});
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        setState(() => _currentPage = 1);
        ref
            .read(patientProvider.notifier)
            .searchPatients(
              query: _searchController.text.trim(),
              page: 1,
              limit: _pageSize,
              orderBy: _sortField,
              orderDir: _sortAscending ? 'asc' : 'desc',
              category: _selectedCategoryFilter,
              sex: _selectedSexFilter,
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
  // Using exact role checks via shared RolePermissions helpers per the MD:
  //   canCreate/canEdit → clinician, nurse, receptionist, medical_director,
  //     super_admin, system_admin (matches /api/patients roles).
  //   canDelete → medical_director, super_admin, system_admin only.
  bool _canCreate(UserModel? user) => RolePermissions.canRegisterPatient(user?.role);
  bool _canEdit(UserModel? user)   => RolePermissions.canEditPatient(user?.role);
  bool _canDelete(UserModel? user) => RolePermissions.canMergePatients(user?.role);

  Future<void> _refresh() async {
    await ref
        .read(patientProvider.notifier)
        .searchPatients(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          category: _selectedCategoryFilter,
          sex: _selectedSexFilter,
        );
  }

  void _search() {
    setState(() => _currentPage = 1);
    ref
        .read(patientProvider.notifier)
        .searchPatients(
          query: _searchController.text.trim(),
          page: _currentPage,
          limit: _pageSize,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          category: _selectedCategoryFilter,
          sex: _selectedSexFilter,
        );
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategoryFilter = null;
      _selectedSexFilter = null;
      _sortField = 'created_at';
      _sortAscending = false;
      _currentPage = 1;
    });
    _search();
  }

  Future<void> _handleExport() async {
    final patients = ref.read(patientProvider).searchResult?.patients ?? [];
    if (patients.isEmpty) {
      if (!mounted) return;
      AppAlert.info(context, AppStrings.t(ref, 'noPatientsToExport'));
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ExportProgressDialog(),
    );

    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.get<List<int>>(
        '/patients/export',
        options: Options(responseType: ResponseType.bytes),
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) throw Exception('Empty export');

      if (kIsWeb) {
        // On web, open the export URL in a new tab so browser handles download
        final secureStorage = ref.read(secureStorageProvider);
        final token = await secureStorage.getAccessToken();
        var attemptedUrl =
            '${AppConfig.apiBaseUrl.replaceAll(RegExp(r"/\z"), '')}/patients/export';
        if (token != null && token.isNotEmpty) {
          attemptedUrl =
              '$attemptedUrl?authToken=${Uri.encodeComponent(token)}';
        }
        await launchUrlString(attemptedUrl, webOnlyWindowName: '_blank');
        if (!mounted) return;
        Navigator.of(context).pop();
        AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowser'));
      } else {
        try {
          final dir = await getApplicationDocumentsDirectory();
          final filename =
              'patients_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
          final file = File('${dir.path}/$filename');
          await file.writeAsBytes(bytes);

          if (!mounted) return;
          Navigator.of(context).pop();
          AppAlert.success(
            context,
            AppStrings.t(ref, 'exportedPatientsToTemplate')
                .replaceFirst('{n}', '${patients.length}')
                .replaceFirst('{path}', file.path),
          );
        } catch (e) {
          // Fallback: open URL in browser if saving to disk isn't supported
          final secureStorage = ref.read(secureStorageProvider);
          final token = await secureStorage.getAccessToken();
          var attemptedUrl =
              '${AppConfig.apiBaseUrl.replaceAll(RegExp(r"/\z"), '')}/patients/export';
          if (token != null && token.isNotEmpty) {
            attemptedUrl =
                '$attemptedUrl?authToken=${Uri.encodeComponent(token)}';
          }
          // ignore: avoid_print
          print(
            'Failed to save export locally: $e; falling back to browser download: $attemptedUrl',
          );
          await launchUrlString(attemptedUrl, webOnlyWindowName: '_blank');
          if (!mounted) return;
          Navigator.of(context).pop();
          AppAlert.success(context, AppStrings.t(ref, 'exportStartedInBrowserFallback'));
        }
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      // Build diagnostic URL for user to check AppConfig and server
      final secureStorage = ref.read(secureStorageProvider);
      final token = await secureStorage.getAccessToken();
      var attemptedUrl =
          '${AppConfig.apiBaseUrl.replaceAll(RegExp(r"/\z"), '')}/patients/export';
      if (token != null && token.isNotEmpty) {
        attemptedUrl = '$attemptedUrl?authToken=${Uri.encodeComponent(token)}';
      }
      final message = 'Export failed: ${e.toString()}\nTried: $attemptedUrl';
      // Log to console as well
      // ignore: avoid_print
      print(message);
      AppAlert.error(context, message, title: AppStrings.t(ref, 'exportFailedPrefix'));
    }
  }

  Future<void> _handleImport() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => const _ImportDialog(),
    );
    _refresh();
  }

  Future<void> _confirmDelete(PatientModel patient) async {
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
                          AppStrings.t(ref, 'deletePatientDialogTitle'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.t(ref, 'deletePatientConfirmTemplate').replaceFirst('{name}', patient.fullName),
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
      await ref.read(patientProvider.notifier).deletePatient(patient.patientId);
      final state = ref.read(patientProvider);
      if (!mounted) return;
      if (state.error != null) {
        AppAlert.error(context, state.error!, title: AppStrings.t(ref, 'deleteFailedTitle'));
      } else {
        AppAlert.success(context, AppStrings.t(ref, 'patientDeletedSuccessfully'));
      }
    }
  }

  /// Fetches the latest copy of the patient then pushes the full-screen
  /// [PatientDetailScreen] (replaces the previous `showDialog` here). If the
  /// patient was edited from that screen, it pops back with `true`, so we
  /// refresh the list and show the same success feedback as before.
  Future<void> _showPatientDetails(PatientModel patient) async {
    try {
      final detailPatient = await ref
          .read(patientRepositoryProvider)
          .getPatientById(patient.patientId);
      if (!mounted) return;
      final result = await AppRoutes.goToPatientDetail(context, detailPatient);
      if (result == true && mounted) {
        await ref.read(patientProvider.notifier).searchPatients();
        AppAlert.success(context, AppStrings.t(ref, 'patientUpdated'));
      }
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, AppStrings.t(ref, 'unableToLoadPatientDetails'), title: AppStrings.t(ref, 'loadFailedTitle'));
    }
  }

  /// Pushes the full-screen [PatientFormScreen] (replaces the previous
  /// `showDialog` here) for both Add (no patient) and Edit (existing patient).
  ///
  /// On a successful save, goes straight to that patient's detail screen
  /// (instead of dropping back onto the list) — the list is refreshed
  /// silently in the background so it's up to date whenever the user backs
  /// out of the detail screen.
  Future<void> _showPatientForm({PatientModel? patient}) async {
    final saved = await AppRoutes.goToPatientForm(context, patient: patient);
    if (saved == null || !mounted) return;

    // Refresh list in the background to pick up server-side changes.
    unawaited(ref.read(patientProvider.notifier).searchPatients());

    AppAlert.success(
      context,
      patient == null
          ? AppStrings.t(ref, 'patientRegistered')
          : AppStrings.t(ref, 'patientUpdated'),
    );

    await AppRoutes.goToPatientDetail(context, saved);
    // Refresh again once the user returns, in case they made further edits
    // from the detail screen.
    if (mounted) {
      await ref.read(patientProvider.notifier).searchPatients();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final patientState = ref.watch(patientProvider);
    final patients = patientState.searchResult?.patients ?? [];
    final totalPages = patientState.searchResult?.totalPages ?? 1;
    final total = patientState.searchResult?.total ?? 0;
    final isMobile = MediaQuery.of(context).size.width < 760;

    return AuthenticatedShell(
      activeNav: 'patients',
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                          hintText: AppStrings.t(ref, 'searchPatientsHint'),
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon:
                              patientState.isLoading && _searchController.text.isNotEmpty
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
                                        AppStrings.t(ref, 'liveTag'),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.primary,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: AppStrings.t(ref, 'clearSearch'),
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
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _handleImport,
                    icon: const Icon(Icons.upload_file_rounded, size: 16),
                    label: Text(AppStrings.t(ref, 'import')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _handleExport,
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: Text(AppStrings.t(ref, 'exportCsv')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.inkMuted,
                      side: BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                if (_canCreate(authState.user))
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ElevatedButton.icon(
                      onPressed: () => _showPatientForm(),
                      icon: const Icon(Icons.person_add_rounded, size: 16),
                      label: Text(isMobile
                          ? AppStrings.t(ref, 'newShort')
                          : AppStrings.t(ref, 'newPatient')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(0),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Collapsable help section (same pattern as AdmissionsScreen) ──
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() => _helpExpanded = !_helpExpanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 15,
                            color: AppTheme.inkMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.t(ref, 'helpQuickReference'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.inkMuted,
                                ),
                          ),
                          const Spacer(),
                          AnimatedRotation(
                            turns: _helpExpanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 220),
                            child: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              children: [
                                _HelpTip(
                                  icon: Icons.search_rounded,
                                  title: AppStrings.t(ref, 'liveSearchTitle'),
                                  body: AppStrings.t(ref, 'liveSearchBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.remove_red_eye_outlined,
                                  title: AppStrings.t(ref, 'viewingDetailsTitle'),
                                  body: AppStrings.t(ref, 'viewingDetailsBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.edit_outlined,
                                  title: AppStrings.t(ref, 'editingTitle'),
                                  body: AppStrings.t(ref, 'editingBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.delete_outline_rounded,
                                  title: AppStrings.t(ref, 'deletingTitle'),
                                  body: AppStrings.t(ref, 'deletingBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.upload_file_rounded,
                                  title: AppStrings.t(ref, 'importingTitle'),
                                  body: AppStrings.t(ref, 'importingBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.download_rounded,
                                  title: AppStrings.t(ref, 'exportingTitle'),
                                  body: AppStrings.t(ref, 'exportingBodyPatients'),
                                ),
                                _HelpTip(
                                  icon: Icons.person_add_rounded,
                                  title: AppStrings.t(ref, 'newPatientTitle'),
                                  body: AppStrings.t(ref, 'newPatientBodyHint'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryMuted,
                                borderRadius: BorderRadius.circular(0),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.keyboard_rounded,
                                    size: 14,
                                    color: AppTheme.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      AppStrings.t(ref, 'tipPressEnterPatients'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(color: AppTheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    crossFadeState: _helpExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 220),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: _buildPatientList(
                patients,
                totalPages,
                total,
                patientState,
                authState,
                isMobile,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientList(
    List<PatientModel> patients,
    int totalPages,
    int total,
    PatientState patientState,
    AuthState authState,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (patientState.isLoading)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else if (patients.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: AppTheme.inkFaint,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.t(ref, 'noPatientsFoundTryRefresh'),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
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
                                child: _PatientsTable(
                                  patients: patients,
                                  canEdit: _canEdit(authState.user),
                                  canDelete: _canDelete(authState.user),
                                  onView: _showPatientDetails,
                                  onEdit: (p) =>
                                      _showPatientForm(patient: p),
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
        if (patients.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  AppStrings.t(ref, 'showingOfPatientsTemplate')
                      .replaceFirst('{shown}', '${patients.length}')
                      .replaceFirst('{total}', '$total'),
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
                    onPressed: _currentPage > 1 && !patientState.isLoading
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
                        _currentPage < totalPages && !patientState.isLoading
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

/// A custom, compact, full-width table. Unlike [DataTable] (which sizes
/// itself to content and floats inside a horizontal scroll view), this
/// stretches its columns proportionally to fill the available width while
/// still allowing horizontal scroll on very small screens.
class _PatientsTable extends ConsumerWidget {
  final List<PatientModel> patients;
  final bool canEdit;
  final bool canDelete;
  final ValueChanged<PatientModel> onView;
  final ValueChanged<PatientModel> onEdit;
  final ValueChanged<PatientModel> onDelete;

  const _PatientsTable({
    required this.patients,
    required this.canEdit,
    required this.canDelete,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  static const _flexes = [2, 4, 3, 2, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'hospitalNoHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'patientColumnHeader'), flex: 4),
              _HeaderCell(AppStrings.t(ref, 'idPassportHeader'), flex: 3),
              _HeaderCell(AppStrings.t(ref, 'sexHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'categoryHeader'), flex: 2),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 2, alignEnd: true),
            ],
          ),
        ),
        ...patients.asMap().entries.map((entry) {
          final index = entry.key;
          final patient = entry.value;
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
                  child: Text(
                    patient.hospitalNo,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (patient.imageUrl != null && patient.imageUrl!.isNotEmpty)
                        Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(right: 10, top: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.border, width: 1),
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: Image.network(
                            patient.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.person_rounded,
                              size: 20,
                              color: AppTheme.inkMuted,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              patient.fullName,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (patient.phone.isNotEmpty)
                              Text(
                                patient.phone,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.inkMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    patient.nationalId.isNotEmpty
                        ? patient.nationalId
                        : patient.passportNo?.isNotEmpty == true
                        ? patient.passportNo!
                        : AppStrings.t(ref, 'notApplicableShort'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    translatedPatientOption(ref, sexLabelKeys, patient.sex).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.inkMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: _CategoryBadge(category: patient.category),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewDetailsTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(patient),
                      ),
                      if (canEdit)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'editPatientTooltip'),
                          icon: Icons.edit_outlined,
                          onPressed: () => onEdit(patient),
                        ),
                      if (canDelete)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'deletePatientTooltip'),
                          icon: Icons.delete_outline_rounded,
                          color: AppTheme.error,
                          onPressed: () => onDelete(patient),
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

class _CategoryBadge extends ConsumerWidget {
  final String category;
  const _CategoryBadge({required this.category});

  static const _labelKeys = {
    'outpatient': 'categoryOutpatient',
    'inpatient': 'categoryInpatient',
    'student': 'categoryStudent',
    'staff': 'categoryStaff',
    'private': 'categoryPrivate',
    'referred': 'categoryReferred',
    'emergency': 'categoryEmergency',
    'research_participant': 'categoryResearchParticipant',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = category.trim().toLowerCase().replaceAll(' ', '_');
    final isInpatient = normalized == 'inpatient';
    final color = isInpatient ? AppTheme.warning : AppTheme.primary;
    final bg = isInpatient ? AppTheme.warningMuted : AppTheme.primaryMuted;
    final labelKey = _labelKeys[normalized];
    final label = normalized.isEmpty
        ? AppStrings.t(ref, 'categoryOutpatient')
        : labelKey != null
            ? AppStrings.t(ref, labelKey)
            : displayPatientOptionLabel(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(0),
      ),
      child: Text(
        label,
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

// ─────────────────────────────────────────────────────────────────────────────
// Export progress dialog
// ─────────────────────────────────────────────────────────────────────────────
class _ExportProgressDialog extends StatefulWidget {
  const _ExportProgressDialog();

  @override
  State<_ExportProgressDialog> createState() => _ExportProgressDialogState();
}

class _ExportProgressDialogState extends State<_ExportProgressDialog> {
  double _progress = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      setState(() => _progress = (_progress + 0.06).clamp(0.0, 1.0));
      if (_progress >= 1.0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.download_rounded,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    AppStrings.t(ref, 'exportingPatientsTitle'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.t(ref, 'preparingCsvFile'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 6,
                  backgroundColor: AppTheme.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(_progress * 100).toInt()}%',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: AppTheme.inkMuted),
              ),
            ],
          ),
        ),
      ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Import dialog — file pick + progress + result summary
// ─────────────────────────────────────────────────────────────────────────────
class _ImportDialog extends ConsumerStatefulWidget {
  const _ImportDialog();

  @override
  ConsumerState<_ImportDialog> createState() => _ImportDialogState();
}

enum _ImportStep { idle, picked, processing, done, error }

class _ImportDialogState extends ConsumerState<_ImportDialog> {
  _ImportStep _step = _ImportStep.idle;
  String? _fileName;
  int? _fileSize;
  Uint8List? _fileBytes;
  double _progress = 0;
  int _imported = 0;
  int _skipped = 0;
  String? _errorMessage;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final typeGroup = XTypeGroup(extensions: ['csv', 'xlsx']);
      final XFile? picked = await openFile(acceptedTypeGroups: [typeGroup]);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      setState(() {
        _fileName = picked.name;
        _fileSize = bytes.length;
        _fileBytes = bytes;
        _step = _ImportStep.picked;
      });
    } catch (e) {
      setState(() {
        _errorMessage = AppStrings.t(ref, 'failedToPickFileTemplate').replaceFirst('{error}', '$e');
        _step = _ImportStep.error;
      });
    }
  }

  Future<void> _startImport() async {
    if (_fileBytes == null || _fileName == null) {
      setState(() {
        _errorMessage = AppStrings.t(ref, 'noFileSelected');
        _step = _ImportStep.error;
      });
      return;
    }

    setState(() {
      _step = _ImportStep.processing;
      _progress = 0;
      _imported = 0;
      _skipped = 0;
      _errorMessage = null;
    });

    try {
      final apiClient = ref.read(apiClientProvider);
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(_fileBytes!, filename: _fileName),
      });

      final response = await apiClient.post('/patients/import', data: formData);

      final data = response.data is Map
          ? response.data['data'] ?? response.data
          : response.data;
      setState(() {
        _imported = data['imported'] ?? 0;
        _skipped = data['skipped'] ?? 0;
        _step = _ImportStep.done;
      });
    } catch (e) {
      final attemptedUrl =
          '${AppConfig.apiBaseUrl.replaceAll(RegExp(r"/\z"), '')}/patients/import';
      // ignore: avoid_print
      print('Import failed: $e\nTried: $attemptedUrl');
      setState(() {
        _errorMessage = '${e.toString()}\nTried: $attemptedUrl';
        _step = _ImportStep.error;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: screenSize.height - MediaQuery.of(context).viewInsets.bottom - 48,
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Icon(
                    Icons.upload_file_rounded,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      AppStrings.t(ref, 'importPatientsTitle'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Spacer(),
                  if (_step != _ImportStep.processing)
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.t(ref, 'acceptedFormatsCsvXlsx'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),

              // ── IDLE: drop zone ──────────────────────────────────────
              if (_step == _ImportStep.idle) ...[
                GestureDetector(
                  onTap: _pickFile,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryMuted,
                      border: Border.all(color: AppTheme.primary, width: 1.5),
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 36,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.t(ref, 'clickToBrowseFile'),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.t(ref, 'csvOrXlsxMax10Mb'),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Template hint
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppTheme.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AppStrings.t(ref, 'requiredColumnsHint'),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ],

              // ── PICKED: file info + confirm ───────────────────────────
              if (_step == _ImportStep.picked) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryMuted,
                          borderRadius: BorderRadius.circular(0),
                        ),
                        child: const Icon(
                          Icons.description_rounded,
                          color: AppTheme.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _fileName ?? '',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _formatBytes(_fileSize ?? 0),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppTheme.inkMuted,
                        ),
                        onPressed: () =>
                            setState(() => _step = _ImportStep.idle),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            setState(() => _step = _ImportStep.idle),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                        ),
                        child: Text(AppStrings.t(ref, 'changeFileWord')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _startImport,
                        icon: const Icon(Icons.upload_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'startImportWord')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // ── PROCESSING ────────────────────────────────────────────
              if (_step == _ImportStep.processing) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryMuted,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_rounded,
                        color: AppTheme.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _fileName ?? '',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.t(ref, 'processingRowsEllipsis'),
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(_progress * 100).toInt()}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: AppTheme.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t(ref, 'pleaseWaitDoNotClose'),
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: AppTheme.inkMuted),
                ),
              ],

              // ── DONE ─────────────────────────────────────────────────
              if (_step == _ImportStep.done) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4ED),
                    border: Border.all(color: AppTheme.success),
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.success,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.t(ref, 'importCompleteTitle'),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.success,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ResultRow(
                        Icons.person_add_rounded,
                        AppStrings.t(ref, 'recordsImportedLabel'),
                        '$_imported',
                        AppTheme.success,
                      ),
                      const SizedBox(height: 6),
                      _ResultRow(
                        Icons.warning_amber_rounded,
                        AppStrings.t(ref, 'recordsSkippedLabel'),
                        '$_skipped',
                        AppTheme.warning,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                    ),
                    child: Text(AppStrings.t(ref, 'doneWord')),
                  ),
                ),
              ],

              // ── ERROR ─────────────────────────────────────────────────
              if (_step == _ImportStep.error) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.errorMuted,
                    border: Border.all(color: AppTheme.error.withOpacity(0.4)),
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppTheme.error,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage ?? AppStrings.t(ref, 'anErrorOccurred'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _step = _ImportStep.idle),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0),
                      ),
                    ),
                    child: Text(AppStrings.t(ref, 'tryAgainWord')),
                  ),
                ),
              ],
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _ResultRow(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
      Text(
        value,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ],
  );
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
