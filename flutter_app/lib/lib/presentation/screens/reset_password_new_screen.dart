import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// Step 3 (final) of the forgot-password flow: set a new password, using
/// the short-lived resetToken issued once ResetPasswordOtpScreen's code
/// verified successfully. Same AuthShell/field-styling conventions as the
/// rest of this flow.
///
/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` so it has both an English and Chichewa
/// translation — don't add a new hardcoded `Text('...')` here.
class ResetPasswordNewScreen extends ConsumerStatefulWidget {
  const ResetPasswordNewScreen({Key? key}) : super(key: key);
  @override
  ConsumerState<ResetPasswordNewScreen> createState() => _ResetPasswordNewScreenState();
}

class _ResetPasswordNewScreenState extends ConsumerState<ResetPasswordNewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _generalError;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authProvider).pendingResetToken == null) {
        // No verified OTP session to act on — send back to the start of
        // the flow rather than showing a form that will just fail.
        AppRoutes.goToForgotPassword(context);
      }
    });
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    setState(() => _generalError = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(authProvider.notifier).resetPasswordWithOtp(
            newPassword: _newPasswordController.text,
            confirmPassword: _confirmPasswordController.text,
          );
      if (!mounted) return;
      setState(() => _done = true);
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    if (_done) {
      return AuthShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: AppTheme.successMuted, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_outline_rounded, color: AppTheme.success, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.t(ref, 'passwordResetSuccessTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.t(ref, 'passwordResetSuccessBody'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.t(ref, 'backToLogin'),
                onPressed: () => AppRoutes.goToLogin(context),
              ),
            ),
          ],
        ),
      );
    }

    return AuthShell(
      child: Form(
        key: _formKey,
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
                    decoration: const BoxDecoration(color: AppTheme.primaryMuted, shape: BoxShape.circle),
                    child: const Icon(Icons.password_rounded, color: AppTheme.primary, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(ref, 'setNewPasswordTitle'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t(ref, 'setNewPasswordSubtitle'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (_generalError != null) ...[
              ErrorBanner(message: _generalError!),
              const SizedBox(height: 14),
            ],

            FieldLabel(AppStrings.t(ref, 'newPassword')),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: '••••••••',
              controller: _newPasswordController,
              obscureText: _obscureNew,
              validator: (String? v) => Validators.validatePassword(v),
              helperText: AppStrings.t(ref, 'passwordMustContainRequirements'),
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.inkFaint, size: 16),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscureNew = !_obscureNew),
                child: Icon(
                  _obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppTheme.inkFaint,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),

            FieldLabel(AppStrings.t(ref, 'confirmNewPassword')),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: '••••••••',
              controller: _confirmPasswordController,
              obscureText: _obscureConfirm,
              validator: (String? v) =>
                  Validators.validatePasswordConfirm(v, _newPasswordController.text),
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.inkFaint, size: 16),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
                child: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppTheme.inkFaint,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.t(ref, 'resetPasswordButton'),
                onPressed: () => _handleReset(),
                isLoading: authState.isLoading,
                isEnabled: !authState.isLoading,
              ),
            ),
            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () {
                  ref.read(authProvider.notifier).clearPasswordResetState();
                  AppRoutes.goToLogin(context);
                },
                child: Text(AppStrings.t(ref, 'backToLogin')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
