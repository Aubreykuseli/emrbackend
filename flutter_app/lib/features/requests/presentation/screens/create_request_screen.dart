// ============================================================
// AgentWanga — Create Request Screen (with AI Request Writer)
// Feature 1: AI Request Writer — free 3/month, Pro unlimited
// ============================================================

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../shared/models/models.dart';
import '../../../../shared/providers/auth_state.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../shared/services/offline_supabase_service.dart';
import '../../../../shared/services/groq_ai_service.dart';
import '../../../../shared/services/ai_notification_service.dart';
import '../../../../shared/services/ai_usage_tracker.dart';
import '../widgets/smart_agent_matcher_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/category_picker_sheet.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../core/l10n/app_localizations.dart';
import 'my_requests_screen.dart' show myRequestsProvider;

final _crCategoriesProvider = FutureProvider.autoDispose<List<Category>>((ref) {
  return ref.read(supabaseServiceProvider).getCategories();
});

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key});
  @override
  ConsumerState<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _titleCtrl     = TextEditingController();
  final _descCtrl      = TextEditingController();
  final _budgetMinCtrl = TextEditingController();
  final _budgetMaxCtrl = TextEditingController();
  final _locationCtrl  = TextEditingController();
  final _roughIdeaCtrl = TextEditingController();

  Category? _selectedCategory;
  bool _loading    = false;
  bool _aiLoading  = false;
  bool _aiExpanded = false;
  String? _aiError;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _budgetMinCtrl.dispose();
    _budgetMaxCtrl.dispose();
    _locationCtrl.dispose();
    _roughIdeaCtrl.dispose();
    super.dispose();
  }

  Future<void> _runAiWriter() async {
    final idea = _roughIdeaCtrl.text.trim();
    if (idea.isEmpty) {
      setState(() => _aiError = 'Describe what you need first.');
      return;
    }
    setState(() { _aiLoading = true; _aiError = null; });

    final gateCtx = await ref.read(aiGateContextProvider.future);
    if (gateCtx == null) {
      setState(() { _aiLoading = false; _aiError = 'Not logged in.'; });
      return;
    }

    final gate = await gateCtx.check(AiFeature.requestWriter);
    if (!mounted) return;

    if (gate is AiGateBlocked) {
      setState(() { _aiLoading = false; _aiError = gate.reason; });
      if (gate.needsPro) _showProUpsell();
      return;
    }

    final result = await groqAi.expandServiceRequest(
      roughIdea: idea,
      location: _locationCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _aiLoading = false);

    if (result is AiError) {
      setState(() => _aiError = (result as AiError).message);
      return;
    }

    await gateCtx.finalizeSuccess(AiFeature.requestWriter);

    try {
      final data = parseAiJsonMap((result as AiSuccess).text);
      _titleCtrl.text     = (data['title'] as String? ?? '').trim();
      _descCtrl.text      = (data['description'] as String? ?? '').trim();
      _budgetMinCtrl.text = (data['budgetMin'] != null)
          ? (data['budgetMin'] as num).toInt().toString() : '';
      _budgetMaxCtrl.text = (data['budgetMax'] != null)
          ? (data['budgetMax'] as num).toInt().toString() : '';

      final sugCat = (data['suggestedCategory'] as String? ?? '').toLowerCase();
      final cats   = ref.read(_crCategoriesProvider).asData?.value ?? [];
      final matched = cats.where((c) =>
          c.name.toLowerCase().contains(sugCat) ||
          sugCat.contains(c.name.toLowerCase())).firstOrNull;
      if (matched != null) setState(() => _selectedCategory = matched);

      setState(() => _aiExpanded = false);
      final coinsUsed = (gate is AiGateAllowed) ? (gate as AiGateAllowed).coinsDeducted : 0;
      // Notify: result is ready
      if (gateCtx != null) {
        unawaited(AiNotificationService.notifyAiResultReady(
          userId: gateCtx.userId,
          feature: AiFeature.requestWriter,
        ));
      }
      if (mounted) {
        AppSnackBar.success(context, coinsUsed > 0
            ? 'AI filled your request ($coinsUsed coins used)'
            : 'AI filled your request — review and post!');
      }
    } catch (_) {
      setState(() => _aiError = 'AI returned an unexpected format. Try again.');
    }
  }

  Future<void> _submit() async {
    final s = S.of(context);
    if (_titleCtrl.text.trim().isEmpty || _descCtrl.text.trim().isEmpty) {
      AppSnackBar.info(context, 'Title and description are required.');
      return;
    }
    
    // Validate budget range
    final minBudget = double.tryParse(_budgetMinCtrl.text);
    final maxBudget = double.tryParse(_budgetMaxCtrl.text);
    if (minBudget != null && maxBudget != null && minBudget > maxBudget) {
      AppSnackBar.error(context, 'Minimum budget cannot exceed maximum budget.');
      return;
    }
    
    setState(() => _loading = true);
    try {
      final req = await ref.read(supabaseServiceProvider).createRequest({
        'title':       _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'budget_min':  minBudget,
        'budget_max':  maxBudget,
        'location':    _locationCtrl.text.trim(),
        'category_id': _selectedCategory?.id,
      });
      await ref.read(offlineSupabaseServiceProvider).invalidateRequests();
      ref.invalidate(myRequestsProvider);
      if (mounted) context.go('/request/${req.id}');
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, s.couldNotPostRequest);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showProUpsell() {
    final s = S.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colorSurface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.rocket_launch_outlined,
              size: 40, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(s.upgradeToProBtn,
              style: AppTypography.headingLarge(context).copyWith(fontWeight: FontWeight.w700, color: context.colorTextHigh)),
          const SizedBox(height: 8),
          Text('Get unlimited AI Request Writing, Smart Matching, and more.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colorTextLow)),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(width: double.infinity,
            child: FilledButton(
              onPressed: () { Navigator.pop(context); context.push('/pro-upgrade'); },
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md)),
              child: Text(s.viewProPlans,
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final rolesAsync = ref.watch(currentUserRolesProvider);
    return rolesAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error:   (_, __) => Scaffold(body: Center(child: Text(s.errorLoadingProfile))),
      data:    (roles) {
        // FIX (Bug 2, verified sufficient): this guard needed no code change.
        // It was only ever wrong because promote_to_agent() used to wipe the
        // seeker role from roles[] (Bug 1). Now that promotion is additive,
        // a dual-role (seeker+agent) user has roles.isSeeker == true and can
        // post requests exactly like a pure seeker, while a pure agent who
        // has never held the seeker role is still correctly blocked here.
        if (!roles.isSeeker) {
          return Scaffold(
            appBar: AppBar(leading: AppBackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/feed'))),
            body: Center(child: Text(s.providersCannotPost)),
          );
        }
        return _buildForm(context);
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    final s = S.of(context);
    final hPad = ResponsiveLayout.horizontalPadding(context);
    final catsAsync = ref.watch(_crCategoriesProvider);
    return Scaffold(
      backgroundColor: context.colorBg,
      appBar: AppBar(
        leading: AppBackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/feed')),
        title: Text(
          s.postServiceRequestBtn,
          style: AppTypography.subheading(context).copyWith(
            fontWeight: FontWeight.w700,
            color: context.colorTextHigh,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(70, 36),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              ),
              child: _loading
                  ? SizedBox(width: AppSpacing.lg, height: AppSpacing.lg,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(s.postLabel,
                      style: AppTypography.labelLarge(context).copyWith(
                        fontWeight: FontWeight.w700,
                      )),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(hPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // AI Writer Banner
          _AiWriterBanner(
            expanded:      _aiExpanded,
            loading:       _aiLoading,
            error:         _aiError,
            roughIdeaCtrl: _roughIdeaCtrl,
            onToggle:      () => setState(() { _aiExpanded = !_aiExpanded; _aiError = null; }),
            onGenerate:    _runAiWriter,
          ),
          const SizedBox(height: 12),
          // Smart Matcher — find existing agents before posting
          Consumer(builder: (ctx, r, _) {
            final idea = _titleCtrl.text.isNotEmpty
                ? _titleCtrl.text
                : _roughIdeaCtrl.text;
            if (idea.trim().isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () => showSmartAgentMatcher(ctx, roughNeed: idea),
                icon: Icon(Icons.person_search, size: 16, color: AppColors.primary),
                label: Text(s.findExistingProviders,
                    style: TextStyle(fontSize: 13,
                        color: AppColors.primary)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primary.withOpacity(0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                ),
              ),
            );
          }),
          SizedBox(height: AppSpacing.md),
          Text(
            "Tell providers what you need — the more detail, the better the responses.",
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall(context).copyWith(
              color: context.colorTextLow,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          _F(ctrl: _titleCtrl, label: 'What do you need?',
              hint: 'e.g. Looking for a plumber in Blantyre'),
          _F(ctrl: _descCtrl, label: 'Describe in detail',
              hint: 'The more detail, the better responses you get...', maxLines: 5),
          _F(ctrl: _locationCtrl, label: 'Location',
              hint: 'e.g. Area 25, Blantyre', icon: Icons.location_on_outlined),
          Text('Category',
              style: AppTypography.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colorTextHigh)),
          SizedBox(height: AppSpacing.sm - 2),
          catsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => Text(s.couldNotLoadCategories),
            data: (cats) => CategoryPickerField(
              selected: _selectedCategory,
              categories: cats,
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
          ),
          const SizedBox(height: 16),
          Text(s.budgetRange,
              style: AppTypography.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colorTextHigh)),
          SizedBox(height: AppSpacing.sm),
          Row(children: [
            Expanded(child: AppTextField(
              controller: _budgetMinCtrl,
              label: '',
              hint: 'Min Budget',
              icon: Icons.attach_money_rounded,
              keyboardType: TextInputType.number,
            )),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('–', style: TextStyle(color: context.colorTextLow, fontSize: 18))),
            Expanded(child: AppTextField(
              controller: _budgetMaxCtrl,
              label: '',
              hint: 'Max Budget',
              icon: Icons.attach_money_rounded,
              keyboardType: TextInputType.number,
            )),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Set a realistic budget range to attract qualified providers.',
              style: TextStyle(fontSize: 12, color: context.colorTextLow, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _F({required TextEditingController ctrl, required String label,
    required String hint, int maxLines = 1, IconData? icon}) =>
      Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.lg),
        child: AppTextField(
          controller: ctrl,
          label: label,
          hint: hint,
          icon: icon ?? Icons.description_rounded,
          maxLines: maxLines,
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────

class _AiWriterBanner extends StatelessWidget {
  final bool expanded;
  final bool loading;
  final String? error;
  final TextEditingController roughIdeaCtrl;
  final VoidCallback onToggle;
  final VoidCallback onGenerate;
  _AiWriterBanner({
    required this.expanded, required this.loading, required this.error,
    required this.roughIdeaCtrl, required this.onToggle, required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Container(width: 36, height: 36,
                decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.auto_awesome, color: Colors.white, size: 18)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.aiRequestWriter,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colorTextHigh)),
                Text(s.typeRoughIdeaWrite,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall(context).copyWith(
                        color: context.colorTextLow)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20)),
                child: Text('3 FREE/mo', style: TextStyle(fontSize: 10,
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: context.colorTextMid),
            ]),
          ),
        ),
        if (expanded) ...[
          Divider(height: 1, color: context.colorBorder),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppTextField(
                controller: roughIdeaCtrl,
                label: 'Describe what you need (rough idea is fine)',
                hint: '"I need someone to fix my leaking sink in Blantyre"',
                icon: Icons.lightbulb_outline_rounded,
                maxLines: 3,
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.error_outline, size: 14, color: AppColors.error),
                  const SizedBox(width: 6),
                  Expanded(child: Text(error!, style: TextStyle(
                      fontSize: 12, color: AppColors.error))),
                ]),
              ],
              const SizedBox(height: 12),
              SizedBox(width: double.infinity,
                child: FilledButton.icon(
                  onPressed: loading ? null : onGenerate,
                  icon: loading
                      ? SizedBox(width: 14, height: 14, child:
                          CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Icon(Icons.auto_awesome, size: 16),
                  label: Text(loading ? 'Writing your request…' : 'Generate with AI'),
                  style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}
