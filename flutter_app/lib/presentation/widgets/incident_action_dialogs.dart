import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/incident_model.dart';

/// Status pill for an incident's `status` field (reported / under_review /
/// resolved / closed — matches incidents.controller.js's reviewIncident
/// validStatuses list exactly).
class IncidentStatusBadge extends ConsumerWidget {
  final String status;
  const IncidentStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = switch (normalized) {
      'reported' => AppTheme.accent,
      'under_review' => AppTheme.warning,
      'resolved' => AppTheme.success,
      'closed' => AppTheme.inkMuted,
      _ => AppTheme.inkMuted,
    };
    final bg = switch (normalized) {
      'reported' => AppTheme.accentMuted,
      'under_review' => AppTheme.warningMuted,
      'resolved' => AppTheme.successMuted,
      'closed' => AppTheme.canvas,
      _ => AppTheme.surface,
    };
    final label = switch (normalized) {
      'reported' => AppStrings.t(ref, 'incidentStatusReported'),
      'under_review' => AppStrings.t(ref, 'incidentStatusUnderReview'),
      'resolved' => AppStrings.t(ref, 'incidentStatusResolved'),
      'closed' => AppStrings.t(ref, 'incidentStatusClosed'),
      _ => status.isNotEmpty
          ? '${status[0].toUpperCase()}${status.substring(1)}'
          : AppStrings.t(ref, 'unknownStatus'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Small pill for `severity` (near_miss / no_harm / minor / moderate /
/// severe / death — matches incidents.controller.js's validSeverities).
class IncidentSeverityBadge extends ConsumerWidget {
  final String severity;
  const IncidentSeverityBadge({super.key, required this.severity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = severity.toLowerCase();
    final color = switch (normalized) {
      'death' => AppTheme.error,
      'severe' => AppTheme.error,
      'moderate' => AppTheme.warning,
      'minor' => AppTheme.warning,
      _ => AppTheme.inkMuted,
    };
    final label = switch (normalized) {
      'near_miss' => AppStrings.t(ref, 'severityNearMiss'),
      'no_harm' => AppStrings.t(ref, 'severityNoHarm'),
      'minor' => AppStrings.t(ref, 'severityMinor'),
      'moderate' => AppStrings.t(ref, 'severityModerate'),
      'severe' => AppStrings.t(ref, 'severitySevere'),
      'death' => AppStrings.t(ref, 'severityDeath'),
      _ => severity.isNotEmpty ? '${severity[0].toUpperCase()}${severity.substring(1)}' : '—',
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Governance review dialog — sets status/reviewNotes/rootCause/
/// correctiveAction in one call, matching PUT /:id/review's shape.
/// Modeled on TheatreCancelDialog's structure (a themed AlertDialog that
/// pops the collected values, or null on cancel).
class IncidentReviewDialog extends StatefulWidget {
  final IncidentModel incident;
  const IncidentReviewDialog({super.key, required this.incident});

  @override
  State<IncidentReviewDialog> createState() => _IncidentReviewDialogState();
}

class _IncidentReviewDialogState extends State<IncidentReviewDialog> {
  late String _status;
  final _reviewNotesController = TextEditingController();
  final _rootCauseController = TextEditingController();
  final _correctiveActionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _status = widget.incident.status.toLowerCase() == 'reported' ? 'under_review' : widget.incident.status;
    _reviewNotesController.text = widget.incident.reviewNotes ?? '';
    _rootCauseController.text = widget.incident.rootCause ?? '';
    _correctiveActionController.text = widget.incident.correctiveAction ?? '';
  }

  @override
  void dispose() {
    _reviewNotesController.dispose();
    _rootCauseController.dispose();
    _correctiveActionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incident = widget.incident;
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'reviewIncidentDialogTitle')),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    incident.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'statusLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                    items: [
                      DropdownMenuItem(value: 'reported', child: Text(AppStrings.t(ref, 'incidentStatusReported'))),
                      DropdownMenuItem(value: 'under_review', child: Text(AppStrings.t(ref, 'incidentStatusUnderReview'))),
                      DropdownMenuItem(value: 'resolved', child: Text(AppStrings.t(ref, 'incidentStatusResolved'))),
                      DropdownMenuItem(value: 'closed', child: Text(AppStrings.t(ref, 'incidentStatusClosed'))),
                    ],
                    onChanged: (v) => setState(() => _status = v ?? _status),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _reviewNotesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'reviewNotesLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _rootCauseController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'rootCauseLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _correctiveActionController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'correctiveActionLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
              onPressed: () {
                Navigator.of(context).pop({
                  'status': _status,
                  'reviewNotes': _reviewNotesController.text.trim(),
                  'rootCause': _rootCauseController.text.trim(),
                  'correctiveAction': _correctiveActionController.text.trim(),
                });
              },
              child: Text(AppStrings.t(ref, 'saveReviewAction')),
            ),
          ],
        );
      },
    );
  }
}

/// Closes an incident with resolution notes + corrective actions, matching
/// PUT /:id/close's shape. Modeled on TheatreCancelDialog.
class IncidentCloseDialog extends StatefulWidget {
  final IncidentModel incident;
  const IncidentCloseDialog({super.key, required this.incident});

  @override
  State<IncidentCloseDialog> createState() => _IncidentCloseDialogState();
}

class _IncidentCloseDialogState extends State<IncidentCloseDialog> {
  final _resolutionController = TextEditingController();
  final _correctiveController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _resolutionController.text = widget.incident.reviewNotes ?? '';
    _correctiveController.text = widget.incident.correctiveAction ?? '';
  }

  @override
  void dispose() {
    _resolutionController.dispose();
    _correctiveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incident = widget.incident;
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'closeIncidentDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    incident.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _resolutionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'resolutionNotesLabel'),
                      errorText: _error,
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _correctiveController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'correctiveActionLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'cancel')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
              onPressed: () {
                final resolution = _resolutionController.text.trim();
                if (resolution.isEmpty) {
                  setState(() => _error = AppStrings.t(ref, 'resolutionNotesRequired'));
                  return;
                }
                Navigator.of(context).pop({
                  'resolutionNotes': resolution,
                  'correctiveActions': _correctiveController.text.trim(),
                });
              },
              child: Text(AppStrings.t(ref, 'confirmCloseIncident')),
            ),
          ],
        );
      },
    );
  }
}
