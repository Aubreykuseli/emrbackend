import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

/// Color for a given queue_status value. Single source of truth — this
/// mapping previously existed as three near-identical (but not quite
/// identical) `_statusColor` methods spread across appointments_screen.dart
/// and queue_screen.dart.
Color queueStatusColor(String status) {
  switch (status.toLowerCase()) {
    case QueueStatus.waiting:
      return AppTheme.warning;
    case QueueStatus.called:
      return AppTheme.primary;
    case QueueStatus.inConsultation:
    case 'in_progress':
      return AppTheme.accent;
    case QueueStatus.fastTracked:
      return AppTheme.accentDark;
    case QueueStatus.completed:
      return AppTheme.success;
    case QueueStatus.skipped:
      return AppTheme.error;
    default:
      return AppTheme.inkFaint;
  }
}

/// Small pill showing a queue entry's current status, colored consistently
/// with [queueStatusColor]. Used in the queue list, the appointments table's
/// queue column, and the manual-update picker.
class QueueStatusBadge extends ConsumerWidget {
  final String status;
  final String? prefixText;

  const QueueStatusBadge({super.key, required this.status, this.prefixText});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final color = queueStatusColor(status);
    final label = prefixText == null
        ? formatQueueStatus(status, lang)
        : '$prefixText · ${formatQueueStatus(status, lang)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Popup menu of available next statuses for a queue entry, filtered to
/// only the transitions valid from [currentStatus] (see
/// QueueStatus.validTransitions). Returns an empty (disabled) icon button
/// once the entry is in a terminal state (completed/skipped).
class QueueActionMenu extends ConsumerWidget {
  final String currentStatus;
  final ValueChanged<String> onSelected;
  final double iconSize;

  const QueueActionMenu({
    super.key,
    required this.currentStatus,
    required this.onSelected,
    this.iconSize = 18,
  });

  String _label(WidgetRef ref, String status) {
    switch (status) {
      case QueueStatus.called:
        return AppStrings.t(ref, 'callPatientTooltip');
      case QueueStatus.inConsultation:
        return AppStrings.t(ref, 'queueStatusInConsultation');
      case QueueStatus.completed:
        return AppStrings.t(ref, 'queueStatusCompleted');
      case QueueStatus.skipped:
        return AppStrings.t(ref, 'skipWord');
      case QueueStatus.fastTracked:
        return AppStrings.t(ref, 'fastTrackWord');
      default:
        return formatQueueStatus(status, ref.read(languageProvider));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (QueueStatus.isTerminal(currentStatus)) {
      return Icon(Icons.more_vert_rounded, size: iconSize, color: AppTheme.inkFaint);
    }
    final nextStatuses = QueueStatus.nextStatusesFor(currentStatus);
    return PopupMenuButton<String>(
      tooltip: AppStrings.t(ref, 'queueActionsTooltip'),
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final next in nextStatuses)
          PopupMenuItem(value: next, child: Text(_label(ref, next))),
      ],
      icon: Icon(Icons.more_vert_rounded, size: iconSize),
    );
  }
}
