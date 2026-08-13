import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_shimmer.dart';
import '../../../../shared/models/models.dart';
import '../../../../shared/providers/auth_state.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../shared/services/offline_supabase_service.dart';
import '../../../../shared/providers/offline_helpers.dart';
import '../../../../shared/providers/connectivity_provider.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/utils/proposal_count_helper.dart';
import '../providers/request_proposal_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDERS
// ─────────────────────────────────────────────────────────────────────────────

final myRequestsProvider = StreamProvider.autoDispose<List<ServiceRequest>>((ref) {
  final isOnline = ref.watch(connectivityProvider);
  final offline = ref.read(offlineSupabaseServiceProvider);
  final svc = ref.read(supabaseServiceProvider);
  return offlineAwareStreamRef(
    ref: ref,
    isOnline: isOnline,
    loadCache: () async {
      final r = await offline.getMyRequests();
      return (data: r.requests, fromCache: r.fromCache, stale: r.stale);
    },
    onlineStream: svc.streamMyRequests(),
  );
});

final myRequestResponseCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final requests = await ref.watch(myRequestsProvider.future);
  return requests.fold<int>(0, (sum, r) => sum + r.responseCount);
});

final requestDetailProvider =
    StreamProvider.autoDispose.family<ServiceRequest?, String>((ref, id) {
  final isOnline = ref.watch(connectivityProvider);
  final offline = ref.read(offlineSupabaseServiceProvider);
  final svc = ref.read(supabaseServiceProvider);
  return offlineAwareStreamRef(
    ref: ref,
    isOnline: isOnline,
    loadCache: () async {
      final r = await offline.getRequestDetail(id);
      return (data: r.request, fromCache: r.fromCache, stale: r.stale);
    },
    onlineStream: svc.streamRequestDetail(id),
  );
});

// ─────────────────────────────────────────────────────────────────────────────
// MY REQUESTS SCREEN  (seeker)
// ─────────────────────────────────────────────────────────────────────────────

class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final rolesAsync = ref.watch(currentUserRolesProvider);
    return rolesAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(body: Center(child: Text(s.errorLoadingProfile))),
      data: (roles) {
        // FIX (Bug 2, verified sufficient): no code change needed here either
        // — see create_request_screen.dart for the same reasoning. A
        // dual-role agent now correctly sees their own posted requests.
        if (!roles.isSeeker) {
          return Scaffold(
            appBar: AppBar(
                leading: AppBackButton(
                    onPressed: () => context.canPop() ? context.pop() : context.go('/feed'))),
            body: Center(child: Text(s.serviceProvidersCannotManage)),
          );
        }
        return _MyRequestsBody();
      },
    );
  }
}

class _MyRequestsBody extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final requests = ref.watch(myRequestsProvider);

    return Scaffold(
      backgroundColor: context.colorBg,
      appBar: AppBar(
        backgroundColor: context.colorBg,
        elevation: 0,
        leading: AppBackButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/feed')),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Requests',
                style: AppTypography.headingMedium(context).copyWith(fontWeight: FontWeight.w700,
                    color: context.colorTextHigh)),
            requests.maybeWhen(
              data: (list) {
                final totalProposals = list.fold(0, (s, r) => s + r.responseCount);
                if (totalProposals > 0) {
                  return Text(
                    '$totalProposals new proposal${totalProposals == 1 ? '' : 's'} waiting',
                    style: AppTypography.caption(context).copyWith(color: AppColors.primary,
                        fontWeight: FontWeight.w600),
                  );
                }
                return Text('Post what you need, get proposals',
                    style: AppTypography.caption(context).copyWith(color: context.colorTextMid));
              },
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: context.colorTextMid),
            onPressed: () => ref.invalidate(myRequestsProvider),
          ),
          IconButton(
            icon: Icon(Icons.add_rounded, color: AppColors.primary),
            tooltip: 'Post a Request',
            onPressed: () => context.push('/request/create'),
          ),
        ],
      ),
      body: requests.when(
        loading: () => _ShimmerList(),
        error: (_, __) => _ErrorState(onRetry: () => ref.invalidate(myRequestsProvider)),
        data: (list) {
          if (list.isEmpty) return _EmptyState();
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => ref.invalidate(myRequestsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 100),
              itemCount: list.length,
              itemBuilder: (ctx, i) => RequestCard(request: list[i]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push('/request/create');
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        tooltip: 'Post a Request',
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REQUEST CARD
// ─────────────────────────────────────────────────────────────────────────────

class RequestCard extends ConsumerWidget {
  final ServiceRequest request;
  RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final live = ref.watch(proposalsForRequestProvider(request.id)).valueOrNull;
    final count = effectiveProposalCount(
      fallbackCount: request.responseCount,
      liveProposals: live,
    );
    final hasProposals = count > 0;
    final proposalLabel = hasProposals
        ? '$count proposal${count == 1 ? '' : 's'} →'
        : 'Review proposals';
    final isOpen = request.isOpen;

    return GestureDetector(
      onTap: () => context.push('/request/${request.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: context.colorSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasProposals
                ? AppColors.primary.withValues(alpha: 0.25)
                : context.colorBorder,
            width: hasProposals ? 1.2 : 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: status + category + time ──────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
              child: Row(
                children: [
                  // Open/Closed pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOpen
                          ? AppColors.success.withValues(alpha: 0.1)
                          : context.colorSurface2,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          color: isOpen ? AppColors.success : context.colorTextLow,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isOpen ? 'Open' : 'Closed',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isOpen ? AppColors.success : context.colorTextLow,
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  if (request.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: request.category!.displayColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        request.category!.name,
                        style: TextStyle(
                          fontSize: 11,
                          color: request.category!.displayColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    timeago.format(request.createdAt),
                    style: TextStyle(fontSize: 11, color: context.colorTextLow),
                  ),
                ],
              ),
            ),

            // ── Title + description ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  request.title,
                  style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: context.colorTextHigh, height: 1.25),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Text(
                  request.description,
                  style: TextStyle(fontSize: 13, color: context.colorTextMid, height: 1.45),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),

            // ── Budget ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(children: [
                Icon(Icons.payments_outlined, size: 13, color: context.colorTextLow),
                const SizedBox(width: 4),
                Text(
                  request.budgetDisplay,
                  style: TextStyle(fontSize: 12, color: context.colorTextMid,
                      fontWeight: FontWeight.w500),
                ),
              ]),
            ),

            const SizedBox(height: 10),
            const Divider(height: 1),

            // ── Bottom row: proposals CTA + expiry ─────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Row(children: [
                // Proposals badge / CTA
                GestureDetector(
                  onTap: () => context.push(
                        '/request/${request.id}/proposals',
                        extra: request.title),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: hasProposals
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : context.colorSurface2,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: hasProposals
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : context.colorBorder,
                      ),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        Icons.inbox_rounded,
                        size: 14,
                        color: hasProposals ? AppColors.primary : context.colorTextLow,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        proposalLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: hasProposals ? AppColors.primary : context.colorTextLow,
                        ),
                      ),
                    ]),
                  ),
                ),

                const Spacer(),

                // Expiry / renew
                if (request.isClosingSoon && isOpen)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.schedule_rounded, size: 11, color: AppColors.gold),
                      const SizedBox(width: 4),
                      Text('Closes in ${request.daysUntilExpiry}d',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                              color: AppColors.gold)),
                    ]),
                  )
                else if (!isOpen)
                  _RenewButton(request: request, ref: ref),

                // Chevron
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded,
                    size: 18, color: context.colorTextLow),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _RenewButton extends StatefulWidget {
  final ServiceRequest request;
  final WidgetRef ref;
  _RenewButton({required this.request, required this.ref});
  @override
  State<_RenewButton> createState() => _RenewButtonState();
}

class _RenewButtonState extends State<_RenewButton> {
  bool _loading = false;

  Future<void> _renew() async {
    setState(() => _loading = true);
    try {
      await widget.ref.read(supabaseServiceProvider).renewRequest(widget.request.id);
      widget.ref.invalidate(myRequestsProvider);
      if (mounted) {
        AppSnackBar.success(context, 'Request renewed for 30 days!');
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.error(context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _loading ? null : _renew,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: _loading
          ? SizedBox(
              width: 12, height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.refresh_rounded, size: 12, color: AppColors.primary),
              const SizedBox(width: 4),
              Text('Renew 30d',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: AppColors.primary)),
            ]),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// EMPTY + ERROR + SHIMMER
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AppEmptyState(
        icon: Icons.post_add_rounded,
        title: "You haven't posted a request yet",
        subtitle:
            'Tell us what you need and qualified providers will send you proposals.',
        ctaLabel: 'Post My First Request',
        ctaIcon: Icons.add_rounded,
        onCta: () => context.push('/request/create'),
      );
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  _ErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.wifi_off_rounded, size: 48, color: context.colorTextLow),
      const SizedBox(height: 16),
      Text('Could not load requests',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
              color: context.colorTextHigh)),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: onRetry,
        style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: const Text('Retry'),
      ),
    ]),
  );
}

class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: 4,
    itemBuilder: (_, __) => Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colorSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AppShimmerBox(height: 18, width: 70),
          const SizedBox(width: 8),
          AppShimmerBox(height: 18, width: 90),
        ]),
        AppShimmerBox(height: 18, margin: const EdgeInsets.only(top: 8, bottom: 8)),
        AppShimmerBox(height: 13, margin: const EdgeInsets.only(bottom: 8)),
        AppShimmerBox(height: 13, margin: const EdgeInsets.only(bottom: 8)),
        AppShimmerBox(height: 13, width: 180, margin: const EdgeInsets.only(bottom: 8)),
        AppShimmerBox(height: 10, width: 120),
      ]),
    ),
  );
}
