import 'package:cached_network_image/cached_network_image.dart';
import '../../../../shared/services/app_cache_manager.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/models/models.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/models/enterprise_models.dart';
import '../../../../shared/services/enterprise_service.dart';
import '../../../../shared/services/order_service.dart';
import '../../../../core/utils/currency_format.dart';
import '../../../../shared/widgets/enterprise_widgets.dart';
import '../../../../shared/widgets/order_escrow_payment_sheet.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/l10n/app_localizations.dart';

class BookNowScreen extends ConsumerStatefulWidget {
  final Listing listing;
  BookNowScreen({super.key, required this.listing});
  @override
  ConsumerState<BookNowScreen> createState() => _BookNowScreenState();
}

class _BookNowScreenState extends ConsumerState<BookNowScreen> {
  final _noteCtrl = TextEditingController();
  final _noteFocusNode = FocusNode();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;
  String? _dateError;
  String? _timeError;
  String? _generalError;
  List<ListingPackage> _packages = [];
  ListingPackage? _selectedPackage;
  FeeBreakdown? _feeBreakdown;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = tomorrow;
    _selectedTime = const TimeOfDay(hour: 9, minute: 0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPackages());
  }

  Future<void> _loadPackages() async {
    final pkgs = await ref.read(enterpriseServiceProvider).getListingPackages(widget.listing.id);
    if (!mounted) return;
    setState(() {
      _packages = pkgs;
      if (pkgs.isNotEmpty) _selectedPackage = pkgs.first;
    });
    _updateFee();
  }

  Future<void> _updateFee() async {
    final gross = _selectedPackage?.price ?? widget.listing.price ?? 0;
    if (gross <= 0) return;
    final agent = widget.listing.agent;
    final pct = await ref.read(enterpriseServiceProvider).platformFeePercent(
          isPro: agent?.isProActive ?? false,
        );
    setState(() {
      _feeBreakdown = ref.read(enterpriseServiceProvider).computeFeeBreakdown(
            gross: gross,
            feePercent: pct,
          );
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  bool _isValidTime(DateTime date, TimeOfDay time) {
    final now = DateTime.now();
    final selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return selectedDateTime.isAfter(now);
    }
    return true;
  }

  bool _validateInputs() {
    setState(() {
      _dateError = _selectedDate == null ? 'Please select a date' : null;
      _timeError = _selectedTime == null ? 'Please select a time' : null;
      
      if (_selectedDate != null && _selectedTime != null) {
        if (!_isValidTime(_selectedDate!, _selectedTime!)) {
          _timeError = 'Please select a future time';
        }
      }
    });
    
    return _dateError == null && _timeError == null;
  }

  Future<void> _pickDate() async {
    HapticFeedback.lightImpact();
    
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (ctx, child) {
        if (child == null) return const SizedBox.shrink();
        return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        child: child,
      );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateError = null;
        if (_selectedTime != null && !_isValidTime(picked, _selectedTime!)) {
          _timeError = 'Please select a new time';
        }
      });
    }
  }

  Future<void> _pickTime() async {
    HapticFeedback.lightImpact();
    
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (ctx, child) {
        if (child == null) return const SizedBox.shrink();
        return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        child: child,
      );
      },
    );
    
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        _timeError = null;
        if (_selectedDate != null && !_isValidTime(_selectedDate!, picked)) {
          _timeError = 'Cannot select a past time';
        }
      });
    }
  }

  Future<void> _confirmBooking() async {
    final s = S.of(context);
    _noteFocusNode.unfocus();
    
    if (!_validateInputs()) {
      HapticFeedback.heavyImpact();
      return;
    }
    
    HapticFeedback.lightImpact();
    
    setState(() {
      _isSubmitting = true;
      _generalError = null;
    });
    
    try {
      final service = ref.read(supabaseServiceProvider);
      
      final conv = await service.getOrCreateConversation(
        agentId: widget.listing.agentId,
        listingId: widget.listing.id,
      );
      
      final dateStr = _selectedDate != null
          ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
          : 'TBD';
      final timeStr = _selectedTime?.format(context) ?? 'TBD';
      
      // Clean and professional booking message
      final bookingMessage = _noteCtrl.text.isNotEmpty
          ? 'Booking request: ${widget.listing.title} on $dateStr at $timeStr.\n\nNote: ${_noteCtrl.text}'
          : 'Booking request: ${widget.listing.title} on $dateStr at $timeStr.';
      
      await service.sendMessage(
        conversationId: conv.id,
        content: bookingMessage,
      );

      // Create order via service (includes package + due date)
      final dueAt = DateTime.now().add(Duration(
        days: _selectedPackage?.deliveryDays ?? widget.listing.deliveryDays,
      ));
      OrderModel? order;
      try {
        order = await ref.read(orderServiceProvider).createOrder(
              conversationId: conv.id,
              sellerId: widget.listing.agentId,
              listingId: widget.listing.id,
              agreedPrice: _feeBreakdown?.gross ?? _selectedPackage?.price ?? widget.listing.price,
              packageTier: _selectedPackage?.tier,
              dueAt: dueAt,
            );
      } catch (e) {
        debugPrint('[BookNow] order create: $e');
      }

      // Escrow payment if price set
      final payAmount = _feeBreakdown?.gross ?? order?.agreedPrice;
      if (payAmount != null && payAmount > 0 && order != null && mounted) {
        final fee = _feeBreakdown;
        final paid = await showOrderEscrowPayment(
          context,
          orderId: order.id,
          listingId: widget.listing.id,
          serviceTitle: widget.listing.title,
          grossAmount: payAmount,
          platformFee: fee?.platformFee ?? 0,
          netPayout: fee?.netPayout ?? payAmount,
          packageTier: _selectedPackage?.tier,
          deliveryDays: _selectedPackage?.deliveryDays,
          revisions: _selectedPackage?.revisions,
        );
        if (!paid) {
          AppSnackBar.info(context, 'Booking created — complete payment when ready.');
        }
      }

      if (mounted) {
        // Show success snackbar
        AppSnackBar.success(context, 'Deal request sent!', duration: const Duration(seconds: 2));
        
        // Navigate after short delay
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          context.go('/chat/${conv.id}');
        }
      }
    } catch (e) {
      setState(() {
        _generalError = 'Failed to send deal request. Please try again.';
      });
      
      if (mounted) {
        AppSnackBar.info(context, s.failedSend,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: s.retry,
              onPressed: _confirmBooking,
            ));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _formatDateLabel() {
    if (_selectedDate == null) return 'Select date';
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    
    if (_selectedDate!.year == now.year &&
        _selectedDate!.month == now.month &&
        _selectedDate!.day == now.day) {
      return 'Today';
    } else if (_selectedDate!.year == tomorrow.year &&
        _selectedDate!.month == tomorrow.month &&
        _selectedDate!.day == tomorrow.day) {
      return 'Tomorrow';
    }
    return '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // FIX (Bug 2): the old guard blocked ANY pure-agent from booking at all,
    // which was only "safe" because Bug 1 (promote_to_agent) meant no agent
    // ever actually retained the seeker role. Now that dual-role agents
    // exist, any authenticated user — seeker, agent, or dual-role — may book
    // a listing. The only thing we still guard against is genuine
    // self-dealing: an agent booking their own listing. That's keyed on
    // listing ownership, not on role.
    final currentUid = Supabase.instance.client.auth.currentUser?.id;
    if (currentUid != null && currentUid == widget.listing.agentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          AppSnackBar.info(context, s.providersCannotBook);
          context.pop();
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final listing = widget.listing;
    final dateLabel = _formatDateLabel();
    final timeLabel = _selectedTime?.format(context) ?? 'Select time';
    final isValid = _selectedDate != null && _selectedTime != null;
    
    return Scaffold(
      backgroundColor: context.colorBg,
      appBar: AppBar(
        backgroundColor: context.colorBg,
        leading: AppBackButton(onPressed: () {
            HapticFeedback.lightImpact();
            if (_noteCtrl.text.isNotEmpty && !_isSubmitting) {
              AppSheet.confirm(
                context,
                icon: Icons.exit_to_app_rounded,
                iconColor: AppColors.warning,
                title: 'Cancel Deal?',
                body: 'Your deal details will be lost.',
                cancelLabel: 'Stay',
                confirmLabel: 'Leave',
                confirmColor: AppColors.error).then((confirmed) {
                if (confirmed == true && context.mounted) context.pop();
              });
            } else {
              context.canPop() ? context.pop() : context.go('/feed');
            }
          }),
        title: Text(
          'Hire Agent',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headingSmall(context).copyWith(
            fontWeight: FontWeight.w700,
            color: context.colorTextHigh,
          ),
        ),
      ),
      body: ResponsiveLayout.constrainedContent(
        context,
        SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveLayout.horizontalPadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Listing summary card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: context.colorSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colorBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: listing.images.isEmpty
                        ? Icon(
                            Icons.storefront_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 28,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: listing.images.first,
                              cacheManager: AppCacheManager.instance,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: Colors.blue[25],
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.broken_image,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          style: AppTypography.subheading(context).copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colorTextHigh,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(
                          listing.displayPrice,
                          style: AppTypography.bodyMedium(context).copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Package tiers
            if (_packages.isNotEmpty) ...[
              Text(
                'Choose Package',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.colorTextLow,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ..._packages.map((pkg) {
                final sel = _selectedPackage?.tier == pkg.tier;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedPackage = pkg);
                      _updateFee();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel
                              ? Theme.of(context).colorScheme.primary
                              : context.colorBorder,
                          width: sel ? 1.5 : 1,
                        ),
                        color: sel
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06)
                            : context.colorSurface,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pkg.label,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: context.colorTextHigh)),
                                if (pkg.description != null)
                                  Text(pkg.description!,
                                      style: TextStyle(
                                          fontSize: 12, color: context.colorTextMid)),
                                Text('${pkg.deliveryDays} days · ${pkg.revisions} revisions',
                                    style: TextStyle(
                                        fontSize: 11, color: context.colorTextLow)),
                              ],
                            ),
                          ),
                          Text(
                            fmtMWK(pkg.price),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (_feeBreakdown != null) ...[
                const SizedBox(height: 8),
                FeeBreakdownCard(breakdown: _feeBreakdown!),
              ],
              const SizedBox(height: 24),
            ],
            // Date and time selection
            Text(
              'Select Date & Time',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: context.colorTextLow,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerTile(
                        icon: Icons.calendar_today_rounded,
                        label: 'Date',
                        value: dateLabel,
                        onTap: _pickDate,
                        hasError: _dateError != null,
                      ),
                      if (_dateError != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _dateError!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PickerTile(
                        icon: Icons.access_time_rounded,
                        label: 'Time',
                        value: timeLabel,
                        onTap: _pickTime,
                        hasError: _timeError != null,
                      ),
                      if (_timeError != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _timeError!,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Note field
            AppTextField(
              controller: _noteCtrl,
              focusNode: _noteFocusNode,
              label: 'Additional Note (Optional)',
              hint: 'e.g., special requests or questions',
              icon: Icons.notes_outlined,
              maxLines: 3,
              maxLength: 300,
            ),
            const SizedBox(height: 24),
            // Info box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'The provider will respond to your deal request in the chat.',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.colorTextMid,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_generalError != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.error, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _generalError!,
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ResponsiveLayout.horizontalPadding(context),
            0,
            ResponsiveLayout.horizontalPadding(context),
            AppSpacing.lg,
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: (_isSubmitting || !isValid) ? null : _confirmBooking,
              style: ElevatedButton.styleFrom(
                backgroundColor: isValid
                    ? Theme.of(context).colorScheme.primary
                    : context.colorSurface2,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isValid ? 'Confirm Deal' : 'Select Date & Time',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isValid ? Colors.white : context.colorTextLow,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool hasError;

  _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.colorSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasError ? AppColors.error : context.colorBorder,
            width: hasError ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: hasError
                  ? AppColors.error
                  : Theme.of(context).colorScheme.primary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: hasError ? AppColors.error : context.colorTextLow,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: hasError ? AppColors.error : context.colorTextHigh,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}