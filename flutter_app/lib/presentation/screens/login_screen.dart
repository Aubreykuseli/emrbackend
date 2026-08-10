import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart) so it
/// has both an English and Chichewa translation — don't add a new
/// hardcoded `Text('...')` here; add the key to `AppStrings` instead.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Clear the provider error when user starts typing — deferred so it never
  // fires during a build cycle.
  void _onFieldChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(authProvider).error != null) {
        ref.read(authProvider.notifier).clearError();
      }
    });
  }

  Future<void> _handleLogin() async {
    // Clear any previous error before attempting
    if (ref.read(authProvider).error != null) {
      ref.read(authProvider.notifier).clearError();
    }
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;
    final authState = ref.read(authProvider);

    // Error is shown via ref.watch in build() — nothing to do here on failure
    if (authState.error != null) return;

    if (authState.isMFARequired) {
      AppRoutes.goToMFAVerify(context);
    } else if (authState.isAuthenticated) {
      AppRoutes.goToHome(context);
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
                      Icons.medical_services_rounded,
                      color: AppTheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(ref, 'signIn'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t(ref, 'enterCredentials'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Error banner — driven purely by Riverpod state, no local setState
            if (authState.error != null) ...[
              ErrorBanner(message: authState.error!),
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
              onChanged: (_) => _onFieldChanged(),
              prefixIcon: const Icon(Icons.mail_outline, color: AppTheme.inkFaint, size: 16),
            ),
            const SizedBox(height: 12),

            FieldLabel(AppStrings.t(ref, 'password')),
            const SizedBox(height: 8),
            CustomTextField(
              label: '',
              hint: '••••••••',
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: (String? v) => (v == null || v.isEmpty)
                  ? AppStrings.t(ref, 'passwordRequired')
                  : null,
              onChanged: (_) => _onFieldChanged(),
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.inkFaint, size: 16),
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppTheme.inkFaint,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                onPressed: () => AppRoutes.goToForgotPassword(context),
                child: Text(AppStrings.t(ref, 'forgotPassword'), style: const TextStyle(fontSize: 13)),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.t(ref, 'signIn'),
                onPressed: () => _handleLogin(),
                isLoading: authState.isLoading,
                isEnabled: !authState.isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
