// lib/presentation/widgets/sync_status_chip.dart
//
// The persistent status chip from the offline sync UX spec: "the UI never
// waits on the network for anything", non-blocking, present on every
// screen. This is the piece that visibly didn't exist before — nothing
// called SyncService.start() and nothing rendered its status. Both are
// fixed here: SyncBootstrap (below) starts the service once at app
// launch, and SyncStatusChip renders its live state.
//
// Wire into main.dart's MaterialApp:
//   MaterialApp(
//     ...
//     builder: (context, child) => SyncBootstrap(
//       child: Stack(
//         children: [
//           if (child != null) child,
//           const Positioned.fill(child: SafeArea(child: SyncStatusChip())),
//         ],
//       ),
//     ),
//   )
// SyncStatusChip positions its own content bottom-right (bottom-center on
// phones) via Align — Positioned.fill just gives it the whole screen to
// align within, same as AppAlert's toast overlay.
//
// UNVERIFIED like the rest of the Flutter changes — no pubspec.yaml/build
// available here to compile-check this against.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/sync/sync_service.dart';
import 'package:mustteach_emr/presentation/providers/connectivity_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';
import 'package:mustteach_emr/presentation/providers/sync_service_provider.dart';

/// Starts SyncService exactly once per app launch. Wrap the whole app in
/// this (see file header) rather than starting it from a login screen —
/// starting it unconditionally is harmless: with no auth token yet, the
/// first sync attempt's API calls will just 401 and SyncService leaves
/// the mutation as 'pending' to retry, same as any other network failure.
class SyncBootstrap extends ConsumerStatefulWidget {
  final Widget child;
  const SyncBootstrap({super.key, required this.child});

  @override
  ConsumerState<SyncBootstrap> createState() => _SyncBootstrapState();
}

class _SyncBootstrapState extends ConsumerState<SyncBootstrap> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      _started = true;
      // Deferred to after this frame so `ref.read` isn't called during
      // build for a provider that itself triggers side effects on creation.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(syncServiceProvider).start();
      });
    }
    return widget.child;
  }
}

class SyncStatusChip extends ConsumerWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider).valueOrNull ?? true;
    final pending = ref.watch(pendingMutationCountProvider).valueOrNull ?? 0;
    final issues = ref.watch(syncIssueCountProvider).valueOrNull ?? 0;
    final phase = ref.watch(syncPhaseProvider).valueOrNull ?? SyncPhase.idle;

    // Priority order matches the UX spec: a sync issue needs a human
    // decision and outranks everything else; actively syncing is the next
    // most informative state; offline-with-pending-work next; otherwise
    // hide the chip entirely rather than nag with "Synced".
    Widget? content;
    if (issues > 0) {
      content = _Chip(
        color: AppTheme.error,
        tint: AppTheme.errorMuted,
        icon: Icons.error_rounded,
        label: 'Sync issue — $issues',
        onTap: () => _showConflictsSheet(context, ref),
      );
    } else if (phase == SyncPhase.coldPull) {
      content = const _Chip(
        color: AppTheme.info,
        tint: AppTheme.accentMuted,
        spinning: true,
        label: 'Setting up your workspace...'
           
      );
    } else if (phase == SyncPhase.syncing) {
      content = const _Chip(
        color: AppTheme.info,
        tint: AppTheme.accentMuted,
        spinning: true,
        label: 'Syncing…',
      );
    } else if (!isOnline && pending > 0) {
      content = _Chip(
        color: AppTheme.warning,
        tint: AppTheme.warningMuted,
        icon: Icons.cloud_off_rounded,
        label: 'Offline — $pending pending',
        onTap: () => _showPendingSheet(context, ref),
      );
    } else if (!isOnline) {
      content = const _Chip(
        color: AppTheme.inkMuted,
        tint: AppTheme.canvas,
        icon: Icons.cloud_off_rounded,
        label: 'Offline',
      );
    }

    // Online, nothing pending, no issues, not mid-sync — don't nag.
    if (content == null) return const SizedBox.shrink();

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    // Same toast card, same corner logic as AppAlert (see app_alert.dart):
    // bottom-right on wider screens so it sits as a compact card instead
    // of stretching edge-to-edge; bottom-center on phones where there
    // isn't spare width beside it.
    return Align(
      alignment: isMobile ? Alignment.bottomCenter : Alignment.bottomRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isMobile ? screenWidth - 24 : 340),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: content,
        ),
      ),
    );
  }

  void _showConflictsSheet(BuildContext context, WidgetRef ref) {
    final db = ref.read(appDatabaseProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MutationListSheet(
        title: 'Sync issues — needs your decision...',
        db: db,
        statuses: const ['conflict', 'failed'],
        emptyMessage: 'No sync issues....',
      ),
    );
  }

  void _showPendingSheet(BuildContext context, WidgetRef ref) {
    final db = ref.read(appDatabaseProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MutationListSheet(
        title: 'Waiting to sync...',
        db: db,
        statuses: const ['pending', 'syncing'],
        emptyMessage: 'Nothing waiting...',
      ),
    );
  }
}

/// A themed toast-style card — deliberately mirrors AppAlert's
/// `_ToastBanner` card exactly (same surface color, left accent border,
/// circular tinted icon badge, shadow, type sizes) so the sync status
/// reads as the same visual language as every other add/edit/delete
/// notification in the app, not a separate ad-hoc pill.
class _Chip extends StatelessWidget {
  final Color color;
  final Color tint;
  final IconData? icon;
  final bool spinning;
  final String label;
  final VoidCallback? onTap;

  const _Chip({
    required this.color,
    required this.tint,
    this.icon,
    this.spinning = false,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border(left: BorderSide(color: color, width: 3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.14),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Center(
                  child: spinning
                      ? SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(color),
                          ),
                        )
                      : Icon(icon, size: 13, color: color),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.ink,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MutationListSheet extends StatelessWidget {
  final String title;
  final AppDatabase db;
  final List<String> statuses;
  final String emptyMessage;

  const _MutationListSheet({
    required this.title,
    required this.db,
    required this.statuses,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              child: FutureBuilder(
                future: (db.select(db.pendingMutations)..where((t) => t.status.isIn(statuses))).get(),
                builder: (context, snapshot) {
                  final rows = snapshot.data ?? [];
                  if (rows.isEmpty) {
                    return Text(emptyMessage, style: Theme.of(context).textTheme.bodyMedium);
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) {
                      final m = rows[i];
                      return ListTile(
                        dense: true,
                        title: Text('${m.entityType} — ${m.operation}'),
                        subtitle: Text(
                          m.status == 'conflict' || m.status == 'failed'
                              ? (m.lastError ?? 'Needs attention...')
                              : 'Waiting to sync (retries: ${m.retryCount})..',
                        ),
                        // Full conflict resolution (keep mine / take theirs /
                        // manual merge, per the spec's conflict UI section)
                        // isn't built yet — this sheet is read-only visibility
                        // into the outbox, not the resolution screen itself.
                        // Flagged in PHASE4 status doc as the next piece.
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
