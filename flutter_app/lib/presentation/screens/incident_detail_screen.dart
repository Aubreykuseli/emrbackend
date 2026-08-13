import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/incident_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/incident_provider.dart';
import 'package:mustteach_emr/presentation/widgets/allergy_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/incident_action_dialogs.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Full-screen incident view. Mirrors TheatreDetailScreen exactly: pushed
/// via Navigator.push, wrapped in AuthenticatedShell so the sidebar/header
/// stay visible, and pops `true` if anything changed so the list screen
/// knows to refresh its rows. A single page (no tabs) — an incident has
/// one flat set of fields plus a review sub-section, not enough distinct
/// content to warrant tabs.
class IncidentDetailScreen extends ConsumerStatefulWidget {
  final IncidentModel incident;
  const IncidentDetailScreen({super.key, required this.incident});

  @override
  ConsumerState<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends ConsumerState<IncidentDetailScreen> {
  late IncidentModel _incident;
  bool _wasChanged = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _incident = widget.incident;
  }

  Future<void> _reload() async {
    try {
      final fresh = await ref.read(incidentProvider.notifier).getIncidentById(_incident.incidentId);
      if (mounted) setState(() => _incident = fresh);
    } catch (_) {
      // Keep showing the last-known copy if a refresh fails.
    }
  }

  Future<void> _handleReview() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => IncidentReviewDialog(incident: _incident),
    );
    if (result == null || _isBusy) return;

    setState(() => _isBusy = true);
    final success = await ref.read(incidentProvider.notifier).reviewIncident(
          _incident.incidentId,
          status: result['status'],
          reviewNotes: result['reviewNotes'],
          rootCause: result['rootCause'],
          correctiveAction: result['correctiveAction'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'incidentReviewedSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(incidentProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  Future<void> _handleClose() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => IncidentCloseDialog(incident: _incident),
    );
    if (result == null || _isBusy) return;

    setState(() => _isBusy = true);
    final success = await ref.read(incidentProvider.notifier).closeIncident(
          _incident.incidentId,
          resolutionNotes: result['resolutionNotes'],
          correctiveActions: result['correctiveActions'],
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (success) {
      _wasChanged = true;
      await _reload();
      if (mounted) AppAlert.success(context, AppStrings.t(ref, 'incidentClosedSuccess'));
    } else {
      AppAlert.error(
        context,
        ref.read(incidentProvider).error ?? AppStrings.t(ref, 'anErrorOccurred'),
        title: AppStrings.t(ref, 'errorLabel'),
      );
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'medication_error':
        return AppStrings.t(ref, 'incidentTypeMedicationError');
      case 'fall':
        return AppStrings.t(ref, 'incidentTypeFall');
      case 'procedure_complication':
        return AppStrings.t(ref, 'incidentTypeProcedureComplication');
      case 'equipment':
        return AppStrings.t(ref, 'incidentTypeEquipment');
      case 'near_miss':
        return AppStrings.t(ref, 'incidentTypeNearMiss');
      case 'patient_safety':
        return AppStrings.t(ref, 'incidentTypePatientSafety');
      case 'infection_control':
        return AppStrings.t(ref, 'incidentTypeInfectionControl');
      default:
        return AppStrings.t(ref, 'incidentTypeOther');
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13.5, color: AppTheme.ink))),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 760;
    final user = ref.read(authProvider).user;
    final canManage = RolePermissions.canManageIncidents(user?.role);
    final status = _incident.status.toLowerCase();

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
            tooltip: AppStrings.t(ref, 'backToIncidents'),
            onPressed: () => Navigator.of(context).pop(_wasChanged),
          ),
          const SizedBox(width: 4),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(color: AppTheme.warningMuted, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${AppStrings.t(ref, 'incidentsBreadcrumb')} / ${_incident.patientName ?? AppStrings.t(ref, 'unspecifiedPatient')}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.inkMuted, letterSpacing: 0.2),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _typeLabel(_incident.incidentType),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppTheme.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IncidentStatusBadge(status: _incident.status),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (canManage && status != 'closed') ...[
            OutlinedButton.icon(
              onPressed: _isBusy ? null : _handleReview,
              icon: const Icon(Icons.rate_review_outlined, size: 16),
              label: Text(isMobile ? '' : AppStrings.t(ref, 'reviewAction')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accent,
                side: const BorderSide(color: AppTheme.accent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
            ),
            const SizedBox(width: 8),
            if (status == 'under_review' || status == 'resolved')
              OutlinedButton.icon(
                onPressed: _isBusy ? null : _handleClose,
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(isMobile ? '' : AppStrings.t(ref, 'closeIncidentAction')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                ),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthenticatedShell(
      activeNav: 'incidents',
      child: Column(
        children: [
          _buildHeader(context),
          if (_incident.patientId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AllergyBanner(patientId: _incident.patientId!),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.white, border: Border.all(color: AppTheme.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.t(ref, 'incidentDetailsTitle'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const Divider(height: 20),
                        _infoRow(AppStrings.t(ref, 'patientOptionalLabel'), _incident.patientName ?? AppStrings.t(ref, 'unspecifiedPatient')),
                        if (_incident.hospitalNo != null) _infoRow(AppStrings.t(ref, 'hospitalNoLabel'), _incident.hospitalNo!),
                        _infoRow(AppStrings.t(ref, 'incidentTypeLabel'), _typeLabel(_incident.incidentType)),
                        _infoRow(
                          AppStrings.t(ref, 'incidentDateLabel'),
                          _incident.incidentDate.toLocal().toString().split('.').first,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 160,
                                child: Text(AppStrings.t(ref, 'severityLabel'),
                                    style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
                              ),
                              IncidentSeverityBadge(severity: _incident.severity),
                            ],
                          ),
                        ),
                        _infoRow(AppStrings.t(ref, 'reportedByLabel'), _incident.reportedByName ?? AppStrings.t(ref, 'unknown')),
                        if (_incident.reportedAt != null)
                          _infoRow(AppStrings.t(ref, 'reportedAtLabel'), _incident.reportedAt!.toLocal().toString().split('.').first),
                        const SizedBox(height: 6),
                        Text(AppStrings.t(ref, 'descriptionLabel'),
                            style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(_incident.description, style: const TextStyle(fontSize: 13.5, color: AppTheme.ink)),
                        if (_incident.immediateAction != null && _incident.immediateAction!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(AppStrings.t(ref, 'immediateActionOptional'),
                              style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(_incident.immediateAction!, style: const TextStyle(fontSize: 13.5, color: AppTheme.ink)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.white, border: Border.all(color: AppTheme.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.t(ref, 'reviewAndGovernanceTitle'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const Divider(height: 20),
                        if (_incident.reviewNotes == null &&
                            _incident.rootCause == null &&
                            _incident.correctiveAction == null &&
                            _incident.closedAt == null)
                          Text(
                            AppStrings.t(ref, 'notYetReviewed'),
                            style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted, fontStyle: FontStyle.italic),
                          )
                        else ...[
                          if (_incident.reviewNotes != null && _incident.reviewNotes!.isNotEmpty)
                            _infoRow(AppStrings.t(ref, 'reviewNotesLabel'), _incident.reviewNotes!),
                          if (_incident.rootCause != null && _incident.rootCause!.isNotEmpty)
                            _infoRow(AppStrings.t(ref, 'rootCauseLabel'), _incident.rootCause!),
                          if (_incident.correctiveAction != null && _incident.correctiveAction!.isNotEmpty)
                            _infoRow(AppStrings.t(ref, 'correctiveActionLabel'), _incident.correctiveAction!),
                          if (_incident.closedAt != null)
                            _infoRow(AppStrings.t(ref, 'closedAtLabel'), _incident.closedAt!.toLocal().toString().split('.').first),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
