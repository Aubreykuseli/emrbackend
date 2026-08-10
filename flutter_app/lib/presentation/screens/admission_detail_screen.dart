import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/presentation/providers/admission_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/admission_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/allergy_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen admission view. Replaces the previous bare `Scaffold` +
/// `AppBar` screen that "view more" used to push — that older screen had no
/// sidebar/header nav, so navigating to it made the app feel like it had
/// left the EMR shell entirely. This mirrors [PatientDetailScreen] instead:
/// pushed via `Navigator.push`, wrapped in [AuthenticatedShell] so the
/// sidebar and nav stay visible, with the same header + tabs layout.
///
/// Transfer/discharge/edit all happen right here via dialogs (reusing
/// [AdmissionTransferDialog] / [AdmissionDischargeDialog] /
/// [AdmissionEditDialog] — the same ones the admissions list uses), and the
/// screen refreshes itself in place afterwards rather than popping back to
/// the list. If anything changed during this visit, popping back returns
/// `true` so the list knows to refresh its rows.
///
/// NOTE ON LOCALIZATION: user-facing strings here should go through
/// `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart) for
/// English/Chichewa support — please migrate any hardcoded string you touch
/// rather than adding a new one.
class AdmissionDetailScreen extends ConsumerStatefulWidget {
  final AdmissionModel admission;
  const AdmissionDetailScreen({super.key, required this.admission});

  @override
  ConsumerState<AdmissionDetailScreen> createState() => _AdmissionDetailScreenState();
}

class _AdmissionDetailScreenState extends ConsumerState<AdmissionDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late AdmissionModel _admission;
  // Tracks whether the admission was edited/transferred/discharged during
  // this visit, so that backing out to the list afterwards tells it to
  // refresh — same pattern as PatientDetailScreen's `_wasEdited`.
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _admission = widget.admission;
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _canEdit(dynamic user) => RolePermissions.canEditAdmission(user?.role);
  bool _canTransfer(dynamic user) => RolePermissions.canTransferAdmission(user?.role);
  bool _canDischarge(dynamic user) => RolePermissions.canDischargeAdmission(user?.role);

  bool get _isActive => _admission.status.toLowerCase() == 'admitted';

  /// Re-fetches this single admission (online or from the offline cache —
  /// see AdmissionRepositoryImpl.getAdmissionById) and refreshes the screen
  /// in place, instead of relying on the list's search state which this
  /// screen doesn't share.
  Future<void> _reload() async {
    try {
      final fresh = await ref.read(admissionProvider.notifier).getAdmissionById(_admission.admissionId);
      if (mounted) setState(() => _admission = fresh);
    } catch (_) {
      // Keep showing the last-known copy if a refresh fails (e.g. offline
      // and not yet cached) — better than blanking the screen.
    }
  }

  Future<void> _handleEdit() async {
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => AdmissionEditDialog(admission: _admission),
    );
    if (result == null || _isBusy) return;

    setState(() => _isBusy = true);
    final success = await ref.read(admissionProvider.notifier).updateAdmission(
          _admission.admissionId,
          admissionDiagnosis: result['admissionDiagnosis'],
          expectedDischargeDate: result['expectedDischargeDate'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'admissionUpdated'));
    } else {
      AppAlert.error(
        context,
        ref.read(admissionProvider).error ?? AppStrings.t(ref, 'failedToUpdateAdmission'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleTransfer() async {
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => AdmissionTransferDialog(admission: _admission),
    );
    if (result == null || _isBusy) return;
    final toWardId = result['wardId'];
    if (toWardId == null || toWardId.isEmpty) return;

    setState(() => _isBusy = true);
    final success = await ref.read(admissionProvider.notifier).transferPatient(
          _admission.admissionId,
          toWardId: toWardId,
          toBedId: result['bedId'],
          reason: result['reason'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'patientTransferredSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(admissionProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleDischarge() async {
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) => AdmissionDischargeDialog(admission: _admission),
    );
    if (result == null || _isBusy) return;

    setState(() => _isBusy = true);
    final success = await ref.read(admissionProvider.notifier).dischargePatient(
          _admission.admissionId,
          dischargeDestination: result['destination'],
          dischargeCondition: result['condition'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'patientDischargedSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(admissionProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _displayAdmissionType(String value) {
    switch (value.toLowerCase()) {
      case 'elective':
        return AppStrings.t(ref, 'admissionTypeElective');
      case 'emergency':
        return AppStrings.t(ref, 'admissionTypeEmergency');
      case 'medical':
        return AppStrings.t(ref, 'admissionTypeMedical');
      case 'surgical':
        return AppStrings.t(ref, 'admissionTypeSurgical');
      case 'transfer':
        return AppStrings.t(ref, 'admissionTypeTransfer');
      default:
        return value.isEmpty ? AppStrings.t(ref, 'unknown') : value[0].toUpperCase() + value.substring(1);
    }
  }

  String _displayDestination(String? value) {
    switch (value) {
      case 'home':
        return AppStrings.t(ref, 'destinationHome');
      case 'referred':
        return AppStrings.t(ref, 'destinationReferred');
      case 'transferred_facility':
        return AppStrings.t(ref, 'destinationTransferredFacility');
      case 'against_medical_advice':
        return AppStrings.t(ref, 'destinationAgainstMedicalAdvice');
      case 'deceased':
        return AppStrings.t(ref, 'destinationDeceased');
      default:
        return (value == null || value.isEmpty) ? AppStrings.t(ref, 'unknown') : value;
    }
  }

  String _displayCondition(String? value) {
    switch (value) {
      case 'stable':
        return AppStrings.t(ref, 'conditionStable');
      case 'improved':
        return AppStrings.t(ref, 'conditionImproved');
      case 'unchanged':
        return AppStrings.t(ref, 'conditionUnchanged');
      case 'deteriorated':
        return AppStrings.t(ref, 'conditionDeteriorated');
      case 'deceased':
        return AppStrings.t(ref, 'conditionDeceased');
      default:
        return (value == null || value.isEmpty) ? AppStrings.t(ref, 'unknown') : value;
    }
  }

  String _lengthOfStayText() {
    final end = _admission.actualDischargeDate ?? DateTime.now();
    final days = end.difference(_admission.admissionDate).inDays;
    final clamped = days < 0 ? 0 : days;
    final unit = clamped == 1 ? AppStrings.t(ref, 'dayWord') : AppStrings.t(ref, 'daysWord');
    return '$clamped $unit';
  }

  Widget _detailSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.inkFaint,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  /// A single read-only "field" — label on top, value underneath — sized to
  /// sit inside [_grid]. Mirrors PatientDetailScreen's tile styling so the
  /// two detail screens feel like the same product.
  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.inkMuted,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.trim().isNotEmpty ? value : AppStrings.t(ref, 'unknown'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
        ),
      ],
    );
  }

  /// Lays [children] out two-per-row on comfortably wide screens, and
  /// stacks them single-file on narrow ones — same responsive pattern as
  /// PatientDetailScreen.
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
                const SizedBox(height: 16),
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
                const SizedBox(width: 24),
                Expanded(
                  child: hasSecond ? children[i + 1] : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          rows.add(const SizedBox(height: 16));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        );
      },
    );
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: child,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final user = ref.read(authProvider).user;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'backToAdmissions'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_hospital_rounded,
              color: AppTheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'admissionsBreadcrumb')} / ${_admission.patientName ?? AppStrings.t(ref, 'unknown')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.inkMuted,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _admission.patientName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AdmissionStatusBadge(status: _admission.status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (_canTransfer(user) && _isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleTransfer,
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'transferAction')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accent,
                side: const BorderSide(color: AppTheme.accent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (_canDischarge(user) && _isActive) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleDischarge,
              icon: const Icon(Icons.exit_to_app_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'dischargeAction')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(_wasChanged),
            icon: const Icon(Icons.close_rounded, size: 16),
            label: Text(AppStrings.t(ref, 'backToAdmissions')),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
          ),
          if (_canEdit(user)) ...[
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _isBusy ? null : _handleEdit,
              icon: const Icon(Icons.edit_outlined, size: 15),
              label: Text(AppStrings.t(ref, 'editAdmission')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionPatientInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'patientLabel'), _admission.patientName ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldHospitalNo'), _admission.hospitalNo ?? ''),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionAdmissionInfo')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'fieldType'), _displayAdmissionType(_admission.admissionType)),
                      _infoTile(AppStrings.t(ref, 'fieldStatus'), _admission.status.isNotEmpty
                          ? _admission.status[0].toUpperCase() + _admission.status.substring(1)
                          : AppStrings.t(ref, 'unknown')),
                      _infoTile(AppStrings.t(ref, 'fieldAdmitted'), _admission.admissionDate.toFormattedString('dd MMM yyyy')),
                      _infoTile(AppStrings.t(ref, 'lengthOfStayLabel'), _lengthOfStayText()),
                      _infoTile(AppStrings.t(ref, 'fieldDiagnosis'), _admission.admissionDiagnosis ?? ''),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWardBedTab() {
    final user = ref.read(authProvider).user;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailSection(AppStrings.t(ref, 'sectionWardBedAssignment')),
                    const SizedBox(height: 4),
                    _grid([
                      _infoTile(AppStrings.t(ref, 'fieldWard'), _admission.wardName ?? ''),
                      _infoTile(AppStrings.t(ref, 'fieldBed'), _admission.bedNumber ?? ''),
                    ]),
                  ],
                ),
              ),
              if (_canTransfer(user) && _isActive) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    onPressed: _isBusy ? null : _handleTransfer,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                    label: Text(AppStrings.t(ref, 'transferAction')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClinicalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'sectionClinicalInfo')),
                const SizedBox(height: 4),
                _grid([
                  _infoTile(AppStrings.t(ref, 'fieldDiagnosis'), _admission.admissionDiagnosis ?? ''),
                  _infoTile(
                    AppStrings.t(ref, 'fieldExpectedDischarge'),
                    _admission.expectedDischargeDate != null
                        ? _admission.expectedDischargeDate!.toFormattedString('dd MMM yyyy')
                        : AppStrings.t(ref, 'notSet'),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDischargeTab() {
    final user = ref.read(authProvider).user;
    final isDischarged = _admission.status.toLowerCase() == 'discharged';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailSection(AppStrings.t(ref, 'sectionDischargeInfo')),
                const SizedBox(height: 4),
                if (isDischarged)
                  _grid([
                    _infoTile(
                      AppStrings.t(ref, 'fieldActualDischarge'),
                      _admission.actualDischargeDate != null
                          ? _admission.actualDischargeDate!.toFormattedString('dd MMM yyyy')
                          : AppStrings.t(ref, 'unknown'),
                    ),
                    _infoTile(AppStrings.t(ref, 'dischargeDestinationLabel'), _displayDestination(_admission.dischargeDestination)),
                    _infoTile(AppStrings.t(ref, 'dischargeConditionLabel'), _displayCondition(_admission.dischargeCondition)),
                  ])
                else ...[
                  Text(
                    AppStrings.t(ref, 'notYetDischargedMessage'),
                    style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted),
                  ),
                  if (_canDischarge(user) && _isActive) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isBusy ? null : _handleDischarge,
                      icon: const Icon(Icons.exit_to_app_rounded, size: 16),
                      label: Text(AppStrings.t(ref, 'dischargeAction')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'admissions',
      child: Column(
        children: [
          _buildHeader(context),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AllergyBanner(patientId: _admission.patientId),
          ),
          Material(
            color: AppTheme.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.inkMuted,
              indicatorColor: AppTheme.primary,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: AppStrings.t(ref, 'tabOverview')),
                Tab(text: AppStrings.t(ref, 'tabWardAndBed')),
                Tab(text: AppStrings.t(ref, 'tabClinical')),
                Tab(text: AppStrings.t(ref, 'tabDischarge')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildWardBedTab(),
                _buildClinicalTab(),
                _buildDischargeTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
