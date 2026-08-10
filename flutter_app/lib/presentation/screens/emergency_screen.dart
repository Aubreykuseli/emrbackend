import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/emergency_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/emergency_provider.dart';
import 'package:mustteach_emr/presentation/screens/emergency_detail_screen.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/emergency_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/emergency_registration_form.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  bool _includeClosed = false;

  // FIX: this screen previously had no search box, filter/sort row, or
  // help panel — every other list screen (admissions, patients,
  // appointments) has all three. The queue endpoint returns the whole
  // triage board in one call (there's no server-side search/paging for
  // it, unlike admissions), so search/filter/sort here are applied
  // client-side over the already-loaded queue.
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  String? _categoryFilter;
  bool _sortAscending = false; // false = newest arrival first
  bool _helpExpanded = false;

  static const _categoryOptions = <String?>[
    null,
    'immediate',
    'urgent',
    'less_urgent',
    'non_urgent',
    'deceased',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
    });
  }

  void _clearSearch() {
    if (_searchController.text.isEmpty) return;
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _resetFilters() {
    setState(() {
      _categoryFilter = null;
      _sortAscending = false;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  bool _matchesSearch(EmergencyCaseModel item) {
    if (_searchQuery.isEmpty) return true;
    final haystack = [
      item.patientName,
      item.hospitalNo,
      item.presentingEmergency,
      item.tempName,
    ].where((s) => s != null && s.isNotEmpty).map((s) => s!.toLowerCase());
    return haystack.any((s) => s.contains(_searchQuery));
  }

  List<EmergencyCaseModel> _filterAndSort(List<EmergencyCaseModel> items) {
    final filtered = items.where(_matchesSearch).toList();
    filtered.sort((a, b) {
      final aTime = a.arrivalTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.arrivalTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return _sortAscending ? aTime.compareTo(bTime) : bTime.compareTo(aTime);
    });
    return filtered;
  }

  Future<void> _load() => ref.read(emergencyProvider.notifier).loadQueue(includeClosed: _includeClosed);

  Future<void> _openDetail(EmergencyCaseModel item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EmergencyDetailScreen(emergencyCase: item)),
    );
    if (changed == true) await _load();
  }

  Future<void> _handleRegister() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const EmergencyRegistrationForm(),
    );
    if (created == true) await _load();
  }

  Future<void> _handleUpdateTriage(EmergencyCaseModel item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => UpdateTriageDialog(emergencyCase: item),
    );
    if (result == null) return;

    int? asInt(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : int.tryParse(v.toString());
    double? asDouble(dynamic v) => (v == null || (v is String && v.isEmpty)) ? null : double.tryParse(v.toString());

    final updated = await ref.read(emergencyProvider.notifier).updateTriage(
          item.emergencyRegistrationId,
          triageCategory: result['triageCategory'] as String?,
          systolicBP: asInt(result['systolicBP']),
          diastolicBP: asInt(result['diastolicBP']),
          heartRate: asInt(result['heartRate']),
          respiratoryRate: asInt(result['respiratoryRate']),
          temperature: asDouble(result['temperature']),
          spO2: asDouble(result['spO2']),
          consciousnessLevel: result['consciousnessLevel'] as String?,
          painScore: asInt(result['painScore']),
          outcome: result['outcome'] as String?,
        );
    if (!mounted) return;
    if (updated != null) {
      AppAlert.success(context, AppStrings.t(ref, 'triageUpdatedSuccess'));
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  Future<void> _handleEscalate(EmergencyCaseModel item) async {
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => EscalateEmergencyDialog(emergencyCase: item),
    );
    if (result == null) return;

    final ok = await ref.read(emergencyProvider.notifier).escalate(
          emergencyRegistrationId: item.emergencyRegistrationId,
          escalationType: result['escalationType']!,
          reason: result['reason']!,
        );
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'patientEscalatedSuccess'));
    } else {
      AppAlert.error(context, ref.read(emergencyProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'), title: AppStrings.t(ref, 'errorLabel'));
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'immediate':
        return AppStrings.t(ref, 'triageImmediate');
      case 'urgent':
        return AppStrings.t(ref, 'triageUrgent');
      case 'less_urgent':
        return AppStrings.t(ref, 'triageLessUrgent');
      case 'non_urgent':
        return AppStrings.t(ref, 'triageNonUrgent');
      default:
        return AppStrings.t(ref, 'triageDeceased');
    }
  }

  Widget _categorySection(String category, List<EmergencyCaseModel> items, dynamic user) {
    if (items.isEmpty) return const SizedBox.shrink();
    final color = TriageCategoryBadge.colorFor(category);
    final bg = TriageCategoryBadge.bgFor(category);
    final isMobile = MediaQuery.of(context).size.width < 760;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        color: AppTheme.surface,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: bg,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(
                    _categoryLabel(category),
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: color),
                  ),
                  const SizedBox(width: 8),
                  Text('(${items.length})', style: TextStyle(fontSize: 12.5, color: color)),
                ],
              ),
            ),
            // FIX: this used to jump straight from the category banner into
            // bare rows with no column headers at all — every other list
            // screen (appointments, lab results) shows a header row above
            // its rows. Same _HeaderCell/flex pattern as _LabResultsTable.
            Container(
              color: AppTheme.accentMuted,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  _HeaderCell(AppStrings.t(ref, 'patientColumnHeader'), flex: 3),
                  _HeaderCell(AppStrings.t(ref, 'presentingEmergencyLabel'), flex: 4),
                  if (!isMobile) _HeaderCell(AppStrings.t(ref, 'arrivalTimeLabel'), flex: 2),
                  _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: 3, alignEnd: true),
                ],
              ),
            ),
            ...items.asMap().entries.map((e) => _caseRow(e.value, user, isMobile, e.key)),
          ],
        ),
      ),
    );
  }

  Widget _caseRow(EmergencyCaseModel item, dynamic user, bool isMobile, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: index.isEven ? AppTheme.surface : AppTheme.canvas.withOpacity(0.4),
        border: const Border(top: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.patientName ?? AppStrings.t(ref, 'unknown'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.hospitalNo != null)
                  Text(item.hospitalNo!, style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted)),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              item.presentingEmergency,
              style: const TextStyle(fontSize: 12.5),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          if (!isMobile)
            Expanded(
              flex: 2,
              child: Text(
                item.arrivalTime != null ? item.arrivalTime!.toFormattedString('dd MMM, HH:mm') : '—',
                style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
              ),
            ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // FIX: rows had no explicit "View" action — the whole row
                // was tappable instead, which every other table in the app
                // (appointments, lab results) doesn't do; they use a
                // dedicated eye icon. Added here for consistency and
                // dropped the row-level onTap below.
                _RowIconButton(
                  tooltip: AppStrings.t(ref, 'viewEmergencyCaseTooltip'),
                  icon: Icons.remove_red_eye_outlined,
                  onPressed: () => _openDetail(item),
                ),
                if (RolePermissions.canUpdateTriage(user?.role))
                  _RowIconButton(
                    tooltip: AppStrings.t(ref, 'updateTriageDialogTitle'),
                    icon: Icons.edit_outlined,
                    onPressed: () => _handleUpdateTriage(item),
                  ),
                if (RolePermissions.canEscalateEmergency(user?.role) && item.isActive)
                  _RowIconButton(
                    tooltip: AppStrings.t(ref, 'escalateAction'),
                    icon: Icons.arrow_upward_rounded,
                    color: AppTheme.accent,
                    onPressed: () => _handleEscalate(item),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emergencyProvider);
    final user = ref.watch(authProvider).user;
    final queue = state.queue;

    final immediate = _filterAndSort(queue.immediate);
    final urgent = _filterAndSort(queue.urgent);
    final lessUrgent = _filterAndSort(queue.lessUrgent);
    final nonUrgent = _filterAndSort(queue.nonUrgent);
    final deceased = _filterAndSort(queue.deceased);
    final visibleCount = immediate.length + urgent.length + lessUrgent.length + nonUrgent.length + deceased.length;
    final hasActiveFilters = _searchQuery.isNotEmpty || _categoryFilter != null;

    bool showCategory(String category) => _categoryFilter == null || _categoryFilter == category;

    return AuthenticatedShell(
      activeNav: 'emergency',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => _scheduleSearch(),
                            decoration: InputDecoration(
                              labelText: AppStrings.t(ref, 'searchEmergencyLabel'),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                      icon: const Icon(Icons.close_rounded, size: 17),
                                      onPressed: _clearSearch,
                                    ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (RolePermissions.canTriage(user?.role))
                          ElevatedButton.icon(
                            onPressed: _handleRegister,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(AppStrings.t(ref, 'registerEmergencyPatient')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.t(ref, 'filterAndSort'),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.ink,
                                  ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _resetFilters,
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              ),
                              child: Text(AppStrings.t(ref, 'resetLabel')),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 200,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'triageCategoryFilterLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _categoryFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) => setState(() => _categoryFilter = value),
                                    items: _categoryOptions
                                        .map(
                                          (category) => DropdownMenuItem(
                                            value: category,
                                            child: Text(category == null ? AppStrings.t(ref, 'allTriageCategories') : _categoryLabel(category)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: _includeClosed,
                                    onChanged: (v) {
                                      setState(() => _includeClosed = v ?? false);
                                      _load();
                                    },
                                  ),
                                  Text(AppStrings.t(ref, 'includeClosedCasesLabel'), style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                              child: IconButton(
                                tooltip: _sortAscending ? AppStrings.t(ref, 'sortDescending') : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () => setState(() => _sortAscending = !_sortAscending),
                                icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                              child: IconButton(
                                tooltip: AppStrings.t(ref, 'refresh'),
                                icon: const Icon(Icons.refresh_rounded),
                                onPressed: _load,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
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
                              const Icon(Icons.help_outline_rounded, size: 15, color: AppTheme.inkMuted),
                              const SizedBox(width: 8),
                              Text(
                                AppStrings.t(ref, 'helpAndQuickReference'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.inkMuted,
                                    ),
                              ),
                              const Spacer(),
                              AnimatedRotation(
                                turns: _helpExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 220),
                                child: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppTheme.inkMuted),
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
                                      body: AppStrings.t(ref, 'liveSearchBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.add_circle_outline,
                                      title: AppStrings.t(ref, 'registeringPatientsTitle'),
                                      body: AppStrings.t(ref, 'registeringPatientsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.edit_outlined,
                                      title: AppStrings.t(ref, 'updatingTriageTitle'),
                                      body: AppStrings.t(ref, 'updatingTriageBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.monitor_heart_outlined,
                                      title: AppStrings.t(ref, 'resuscitationTitle'),
                                      body: AppStrings.t(ref, 'resuscitationBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.arrow_upward_rounded,
                                      title: AppStrings.t(ref, 'escalationTitle'),
                                      body: AppStrings.t(ref, 'escalationBody'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        crossFadeState: _helpExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // FIX: overflow — same issue as lab_results_screen.dart's
                // results table: this Column wasn't constrained, so once
                // there were enough triage cards to exceed the available
                // height it would overflow instead of scrolling. Wrapped
                // in Expanded + SingleChildScrollView so the category cards
                // scroll within the page instead of pushing past it.
                if (state.isLoading && queue.all.isEmpty)
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (queue.all.isEmpty)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          AppStrings.t(ref, 'noActiveEmergencyCases'),
                          style: const TextStyle(color: AppTheme.inkMuted),
                        ),
                      ),
                    ),
                  )
                else if (visibleCount == 0)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                            const SizedBox(height: 10),
                            Text(
                              AppStrings.t(ref, 'noEmergencyCasesFound'),
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showCategory('immediate')) _categorySection('immediate', immediate, user),
                          if (showCategory('urgent')) _categorySection('urgent', urgent, user),
                          if (showCategory('less_urgent')) _categorySection('less_urgent', lessUrgent, user),
                          if (showCategory('non_urgent')) _categorySection('non_urgent', nonUrgent, user),
                          if (showCategory('deceased')) _categorySection('deceased', deceased, user),
                        ],
                      ),
                    ),
                  ),
                if (queue.all.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      hasActiveFilters
                          ? '${AppStrings.t(ref, 'showingOfEmergencyCases')} $visibleCount ${AppStrings.t(ref, 'ofWord')} ${queue.all.length} ${AppStrings.t(ref, 'emergencyCasesWord')}'
                          : '${queue.all.length} ${AppStrings.t(ref, 'emergencyCasesWord')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.ink),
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

class _HelpTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _HelpTip({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
