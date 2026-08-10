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

/// Step 1 of the forgot-password flow: collect the account email and
/// request a 6-digit OTP be emailed to it. On success, moves on to
/// ResetPasswordOtpScreen (step 2 — same shell/pattern as MFAVerifyScreen).
///
/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` so it has both an English and Chichewa
/// translation — don't add a new hardcoded `Text('...')` here.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _generalError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendCode() async {
    setState(() => _generalError = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(authProvider.notifier).requestPasswordResetOtp(
            email: _emailController.text.trim(),
          );
      if (!mounted) return;
      AppRoutes.goToResetPasswordOtp(context);
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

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
                    decoration: BoxDecoration(
                      color: AppTheme.primaryMuted,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      color: AppTheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(ref, 'forgotPasswordTitle'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t(ref, 'forgotPasswordSubtitle'),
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

            FieldLabel(AppStrings.t(ref, 'emailAddress')),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: 'you@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (String? v) => Validators.validateEmail(v),
              prefixIcon: const Icon(Icons.mail_outline, color: AppTheme.inkFaint, size: 16),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.t(ref, 'sendCode'),
                onPressed: () => _handleSendCode(),
                isLoading: authState.isLoading,
                isEnabled: !authState.isLoading,
              ),
            ),
            const SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () => AppRoutes.goToLogin(context),
                child: Text(AppStrings.t(ref, 'backToLogin')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
