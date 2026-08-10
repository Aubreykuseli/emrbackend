import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/presentation/widgets/queue/queue_status_badge.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// One row in the live queue list: position, patient, check-in time, wait
/// time, status, and the action menu.
///
/// Below [_compactBreakpoint] available width, the fixed 6-column table
/// layout gets too cramped to stay readable (especially at larger system
/// text scales), so this switches to a 2-line card layout instead of
/// squeezing every column into a sliver of space.
class QueueEntryRow extends ConsumerWidget {
  final QueueEntry entry;
  final bool highlighted;
  final ValueChanged<String> onStatusSelected;
  final bool canUpdateStatus;

  const QueueEntryRow({
    super.key,
    required this.entry,
    required this.onStatusSelected,
    this.highlighted = false,
    this.canUpdateStatus = true,
  });

  static const double _compactBreakpoint = 420;

  Widget _actionMenu() {
    return canUpdateStatus
        ? QueueActionMenu(
            currentStatus: entry.status,
            onSelected: onStatusSelected,
          )
        : const Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.inkFaint);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _compactBreakpoint;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: highlighted ? AppTheme.primaryMuted.withOpacity(0.5) : Colors.transparent,
          ),
          child: compact ? _buildCompactRow(context, ref) : _buildTableRow(context),
        );
      },
    );
  }

  Widget _buildTableRow(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 40,
          child: CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.accentMuted,
            child: Text(
              '${entry.queuePosition}',
              style: const TextStyle(
                  color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.patientName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(entry.hospitalNo,
                  style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            entry.checkInTimeDisplay,
            style: const TextStyle(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            entry.waitTimeMinutes != null ? '${entry.waitTimeMinutes}m' : '—',
            style: const TextStyle(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 3,
          child: Align(
            alignment: Alignment.centerLeft,
            child: QueueStatusBadge(status: entry.status),
          ),
        ),
        SizedBox(width: 36, child: _actionMenu()),
      ],
    );
  }

  /// 2-line card layout used on narrow widths: name/hospital no on top,
  /// check-in/wait/status/action wrapped onto a second line so nothing
  /// is ever squeezed below a readable width.
  Widget _buildCompactRow(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: CircleAvatar(
            radius: 13,
            backgroundColor: AppTheme.accentMuted,
            child: Text(
              '${entry.queuePosition}',
              style: const TextStyle(
                  color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.patientName,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(entry.hospitalNo,
                  style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(entry.checkInTimeDisplay, style: const TextStyle(fontSize: 11.5)),
                  Text(
                    entry.waitTimeMinutes != null ? AppStrings.t(ref, 'minWaitTemplate').replaceFirst('{n}', '${entry.waitTimeMinutes}') : '—',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                  ),
                  QueueStatusBadge(status: entry.status),
                ],
              ),
            ],
          ),
        ),
        _actionMenu(),
      ],
    );
  }
}

/// Column headers for [QueueEntryRow] — kept as a separate widget so header
/// and row flex values can never drift apart from each other. Hidden on
/// narrow widths where [QueueEntryRow] switches to its 2-line card layout,
/// since there are no fixed columns to label at that point.
class QueueEntryHeader extends ConsumerWidget {
  const QueueEntryHeader({super.key});

  static const double _compactBreakpoint = 420;
  static const _style = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < QueueEntryRow._compactBreakpoint) {
          return const SizedBox.shrink();
        }
        return Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              const SizedBox(width: 48),
              Expanded(flex: 5, child: Text(AppStrings.t(ref, 'patientColumnHeader'), style: _style)),
              Expanded(flex: 3, child: Text(AppStrings.t(ref, 'checkInShortLabel'), style: _style)),
              Expanded(flex: 2, child: Text(AppStrings.t(ref, 'waitShortLabel'), style: _style)),
              Expanded(flex: 3, child: Text(AppStrings.t(ref, 'statusLabel'), style: _style)),
              const SizedBox(width: 36),
            ],
          ),
        );
      },
    );
  }
}
