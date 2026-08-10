import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/encounter_model.dart';
import 'package:mustteach_emr/presentation/providers/encounter_provider.dart';
import 'package:mustteach_emr/presentation/screens/encounters_screen.dart' show encounterTypeLabel;
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/vitals_form.dart';

/// Full-screen encounter view — same shell/header/card conventions as
/// [AdmissionDetailScreen] (pushed via Navigator.push, wrapped in
/// [AuthenticatedShell] so the sidebar stays visible), kept to a single
/// page rather than AdmissionDetailScreen's 4 tabs since an encounter
/// doesn't have the ward-census/discharge-history surface area that
/// justified tabs there. If anything changed during this visit (closed),
/// popping back returns `true` so the list knows to refresh its rows.
class EncounterDetailScreen extends ConsumerStatefulWidget {
  final EncounterModel encounter;
  const EncounterDetailScreen({super.key, required this.encounter});

  @override
  ConsumerState<EncounterDetailScreen> createState() => _EncounterDetailScreenState();
}

class _EncounterDetailScreenState extends ConsumerState<EncounterDetailScreen> {
  late EncounterModel _encounter;
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _encounter = widget.encounter;
  }

  bool get _isOpen => _encounter.status.toLowerCase() == 'open';

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(encounterProvider.notifier).getEncounterById(_encounter.encounterId);
      if (mounted) setState(() => _encounter = fresh);
    } catch (_) {
      // Keep showing the last-known copy if a refresh fails (e.g. offline
      // and not yet cached) — same fallback as AdmissionDetailScreen._reload.
    }
  }

  Future<void> _handleClose() async {
    final outcomeController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(AppStrings.t(ref, 'closeEncounterDialogTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.t(ref, 'confirmCloseEncounterQuestion')),
            const SizedBox(height: 12),
            TextField(
              controller: outcomeController,
              decoration: InputDecoration(
                labelText: AppStrings.t(ref, 'outcomeOptionalLabel'),
                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.t(ref, 'cancelAction')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.t(ref, 'closeAction')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isBusy = true);
    final success = await ref.read(encounterProvider.notifier).closeEncounter(
          _encounter.encounterId,
          outcome: outcomeController.text.trim().isEmpty ? null : outcomeController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      AppAlert.success(context, AppStrings.t(ref, 'encounterClosedSuccess'));
      await _reload();
    } else {
      AppAlert.error(
        context,
        ref.read(encounterProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleRecordVitals() async {
    final recorded = await showDialog<bool>(
      context: context,
      builder: (_) => VitalsForm(
        initialPatientId: _encounter.patientId,
        initialPatientLabel: _encounter.patientName,
        initialPatientHospitalNo: _encounter.hospitalNo,
        initialEncounterId: _encounter.encounterId,
      ),
    );
    // Recording vitals doesn't change the encounter itself, but flag it so
    // the list screen still refreshes — same as any other action here.
    if (recorded == true) _wasChanged = true;
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.inkFaint,
        letterSpacing: 0.8,
      ),
    );
  }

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
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.ink),
        ),
      ],
    );
  }

  /// Two-per-row on wide screens, single column on narrow ones — same
  /// responsive pattern as AdmissionDetailScreen._grid.
  Widget _grid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final child in children) ...[child, const SizedBox(height: 16)],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += 2) {
          final hasSecond = i + 1 < children.length;
          rows.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 24),
              Expanded(child: hasSecond ? children[i + 1] : const SizedBox.shrink()),
            ],
          ));
          rows.add(const SizedBox(height: 16));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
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
            tooltip: AppStrings.t(ref, 'backToEncounters'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.primaryMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.assignment_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'encountersBreadcrumb')} / ${_encounter.patientName ?? AppStrings.t(ref, 'unknown')}',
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
                        _encounter.patientName ?? AppStrings.t(ref, 'unknown'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _StatusBadge(status: _encounter.status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _handleRecordVitals,
            icon: const Icon(Icons.monitor_heart_rounded, size: 16),
            label: Text(isMobile ? '' : AppStrings.t(ref, 'recordVitalsAction')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
          ),
          const SizedBox(width: 8),
          if (_isOpen) ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleClose,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'closeAction')),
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
            label: Text(AppStrings.t(ref, 'backToEncounters')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.inkMuted,
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'encounters',
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(AppStrings.t(ref, 'navOverview').toUpperCase()),
                            const SizedBox(height: 14),
                            _grid([
                              _infoTile(AppStrings.t(ref, 'encounterTypeLabel'), encounterTypeLabel(ref, _encounter.encounterType)),
                              _infoTile(AppStrings.t(ref, 'patientHeader'), _encounter.patientName ?? AppStrings.t(ref, 'unknown')),
                              _infoTile('${AppStrings.t(ref, 'patientHeader')} No', _encounter.hospitalNo ?? '—'),
                              _infoTile(AppStrings.t(ref, 'departmentHeader'), _encounter.departmentName ?? '—'),
                              _infoTile(AppStrings.t(ref, 'clinicianHeader'), _encounter.clinicianFullName ?? '—'),
                              _infoTile(AppStrings.t(ref, 'dateHeader'), _encounter.createdAt.toLocal().toString().split(' ').first),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(AppStrings.t(ref, 'chiefComplaintLabel').toUpperCase()),
                            const SizedBox(height: 14),
                            _grid([
                              _infoTile(AppStrings.t(ref, 'chiefComplaintLabel'), _encounter.chiefComplaint ?? '—'),
                              _infoTile(AppStrings.t(ref, 'referralReasonOptional').replaceAll(' (optional)', ''),
                                  _encounter.referralReason ?? '—'),
                              _infoTile(AppStrings.t(ref, 'referredFromFacilityOptional').replaceAll(' (optional)', ''),
                                  _encounter.referredFromFacility ?? '—'),
                              if (_encounter.outcome != null) _infoTile(AppStrings.t(ref, 'outcomeOptionalLabel').replaceAll(' (optional)', ''), _encounter.outcome!),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends ConsumerWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = normalized == 'open'
        ? AppTheme.success
        : normalized == 'completed'
            ? AppTheme.secondary
            : normalized == 'transferred'
                ? AppTheme.warning
                : normalized == 'cancelled' || normalized == 'deceased'
                    ? AppTheme.error
                    : AppTheme.inkMuted;
    final bg = normalized == 'open'
        ? AppTheme.successMuted
        : normalized == 'completed'
            ? AppTheme.primaryMuted
            : normalized == 'transferred'
                ? AppTheme.warningMuted
                : AppTheme.surface;
    final label = switch (normalized) {
      'open' => AppStrings.t(ref, 'statusOpen'),
      'completed' => AppStrings.t(ref, 'statusCompleted'),
      'cancelled' => AppStrings.t(ref, 'statusCancelled'),
      'transferred' => AppStrings.t(ref, 'statusTransferred'),
      'deceased' => AppStrings.t(ref, 'statusDeceased'),
      _ => status.isNotEmpty ? '${status[0].toUpperCase()}${status.substring(1)}' : AppStrings.t(ref, 'unknownStatus'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
