import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// Step 2 of the forgot-password flow: enter the 6-digit code emailed to
/// the address collected on ForgotPasswordScreen. Deliberately built as
/// close to MFAVerifyScreen as possible — same shell, same icon-circle +
/// title + subtitle header, same code field + countdown + verify button
/// layout — since this is the same "verify a short code" UX pattern
/// applied to an emailed OTP instead of an authenticator app code. The
/// countdown here is a resend cooldown (this code doesn't roll over the
/// way a TOTP code does), not a rolling code-expiry timer.
///
/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` so it has both an English and Chichewa
/// translation — don't add a new hardcoded `Text('...')` here.
class ResetPasswordOtpScreen extends ConsumerStatefulWidget {
  const ResetPasswordOtpScreen({Key? key}) : super(key: key);
  @override
  ConsumerState<ResetPasswordOtpScreen> createState() => _ResetPasswordOtpScreenState();
}

class _ResetPasswordOtpScreenState extends ConsumerState<ResetPasswordOtpScreen> {
  final _otpController = TextEditingController();
  String? _generalError;
  int _resendCooldown = 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authProvider).pendingResetEmail == null) {
        // Got here without a pending reset (e.g. deep link, app restart) —
        // there's nothing to verify against.
        AppRoutes.goToForgotPassword(context);
        return;
      }
      _startCooldown();
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _resendCooldown = 60);
    _tickCooldown();
  }

  void _tickCooldown() {
    if (!mounted || _resendCooldown <= 0) return;
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _resendCooldown = _resendCooldown > 0 ? _resendCooldown - 1 : 0);
      if (_resendCooldown > 0) _tickCooldown();
    });
  }

  Future<void> _handleVerify() async {
    if (_otpController.text.isEmpty) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'pleaseEnter6DigitCode'));
      return;
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(_otpController.text)) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'codeMustBe6Digits'));
      return;
    }
    setState(() => _generalError = null);
    try {
      await ref.read(authProvider.notifier).verifyPasswordResetOtp(otp: _otpController.text);
      if (!mounted) return;
      AppRoutes.goToResetPasswordNew(context);
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  Future<void> _handleResend() async {
    final email = ref.read(authProvider).pendingResetEmail;
    if (email == null || _resendCooldown > 0) return;
    setState(() => _generalError = null);
    try {
      await ref.read(authProvider.notifier).requestPasswordResetOtp(email: email);
      if (!mounted) return;
      _otpController.clear();
      _startCooldown();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(ref, 'codeResentSuccess'))),
      );
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final email = authState.pendingResetEmail ?? '';

    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryMuted,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_outlined,
                    color: AppTheme.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.t(ref, 'checkYourEmailTitle'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.t(ref, 'weSentCodeToTemplate').replaceAll('{email}', email),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (_generalError != null) ...[
            ErrorBanner(message: _generalError!),
            const SizedBox(height: 14),
          ],

          FieldLabel(AppStrings.t(ref, 'authenticationCode')),
          const SizedBox(height: 8),
          CustomTextField(
            label: '',
            hint: '000000',
            controller: _otpController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            textAlign: TextAlign.center,
            // Without this, typing never rebuilds the screen, so the
            // Verify button's isEnabled check (text.length == 6) stays
            // stuck at its initial (empty) evaluation — same fix
            // MFAVerifyScreen/MFASetupScreen already apply.
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(
            _resendCooldown > 0
                ? AppStrings.t(ref, 'resendCodeInSecondsTemplate').replaceAll('{seconds}', '$_resendCooldown')
                : '',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkFaint),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: CustomButton(
              label: AppStrings.t(ref, 'verifyCode'),
              onPressed: () => _handleVerify(),
              isLoading: authState.isLoading,
              isEnabled: !authState.isLoading && _otpController.text.length == 6,
            ),
          ),
          const SizedBox(height: 12),

          Center(
            child: TextButton(
              onPressed: (_resendCooldown > 0 || authState.isLoading) ? null : _handleResend,
              child: Text(AppStrings.t(ref, 'resendCode')),
            ),
          ),

          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {
                ref.read(authProvider.notifier).clearPasswordResetState();
                AppRoutes.goToLogin(context);
              },
              child: Text(AppStrings.t(ref, 'backToLogin')),
            ),
          ),

          const SizedBox(height: 12),
          Center(
            child: Text(
              AppStrings.t(ref, 'dontShareCode'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
