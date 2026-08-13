import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/theatre_model.dart';

/// Status pill for a theatre booking's `status` field
/// (booked / in_progress / completed / cancelled — matches the real
/// theatre_bookings.status column, see migrations/must_database.sql).
class TheatreStatusBadge extends ConsumerWidget {
  final String status;
  const TheatreStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = switch (normalized) {
      'booked' => AppTheme.accent,
      'in_progress' => AppTheme.warning,
      'completed' => AppTheme.success,
      'cancelled' => AppTheme.error,
      _ => AppTheme.inkMuted,
    };
    final bg = switch (normalized) {
      'booked' => AppTheme.accentMuted,
      'in_progress' => AppTheme.warningMuted,
      'completed' => AppTheme.successMuted,
      'cancelled' => AppTheme.errorMuted,
      _ => AppTheme.surface,
    };
    final label = switch (normalized) {
      'booked' => AppStrings.t(ref, 'theatreStatusBooked'),
      'in_progress' => AppStrings.t(ref, 'theatreStatusInProgress'),
      'completed' => AppStrings.t(ref, 'theatreStatusCompleted'),
      'cancelled' => AppStrings.t(ref, 'theatreStatusCancelled'),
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

/// Small pill for `urgency` (elective / urgent / emergency).
class TheatreUrgencyBadge extends ConsumerWidget {
  final String urgency;
  const TheatreUrgencyBadge({super.key, required this.urgency});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = urgency.toLowerCase();
    final color = switch (normalized) {
      'emergency' => AppTheme.error,
      'urgent' => AppTheme.warning,
      _ => AppTheme.inkMuted,
    };
    final label = switch (normalized) {
      'elective' => AppStrings.t(ref, 'urgencyElective'),
      'urgent' => AppStrings.t(ref, 'urgencyUrgent'),
      'emergency' => AppStrings.t(ref, 'urgencyEmergency'),
      _ => urgency.isNotEmpty ? '${urgency[0].toUpperCase()}${urgency.substring(1)}' : '—',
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

/// Confirms cancellation and collects a required reason, matching
/// AdmissionDischargeDialog's shape — used both from the table row action
/// and from TheatreDetailScreen's "Cancel" button.
class TheatreCancelDialog extends StatefulWidget {
  final TheatreBookingModel booking;
  const TheatreCancelDialog({super.key, required this.booking});

  @override
  State<TheatreCancelDialog> createState() => _TheatreCancelDialogState();
}

class _TheatreCancelDialogState extends State<TheatreCancelDialog> {
  final _reasonController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    return Consumer(
      builder: (context, ref, _) {
        return AlertDialog(
          title: Text(AppStrings.t(ref, 'cancelBookingDialogTitle')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.procedureName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _reasonController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'cancellationReasonLabel'),
                      hintText: AppStrings.t(ref, 'cancellationReasonHint'),
                      errorText: _error,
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
                backgroundColor: AppTheme.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              ),
              onPressed: () {
                final reason = _reasonController.text.trim();
                if (reason.isEmpty) {
                  setState(() => _error = AppStrings.t(ref, 'cancellationReasonRequired'));
                  return;
                }
                Navigator.of(context).pop(reason);
              },
              child: Text(AppStrings.t(ref, 'confirmCancelBooking')),
            ),
          ],
        );
      },
    );
  }
}
