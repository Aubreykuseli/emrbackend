import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/loading_overlay.dart';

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
  String? _generalError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearGeneralError() {
    if (_generalError != null) {
      setState(() => _generalError = null);
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _clearGeneralError();

    try {
      await ref.read(authProvider.notifier).login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      if (!mounted) return;

      final authState = ref.read(authProvider);

      // Check if MFA is required
      if (authState.isMFARequired) {
        AppRoutes.goToMFAVerify(context);
      } else if (authState.isAuthenticated) {
        AppRoutes.goToHome(context);
      }
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  void _handleRegisterTap() {
    AppRoutes.goToRegister(context);
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = context.isSmallScreen;
    final isMobilePortrait = context.isPortrait && isSmallScreen;

    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppTheme.white,
      body: LoadingOverlay(
        isLoading: authState.isLoading,
        message: 'Signing in...',
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobilePortrait ? 20 : 40,
                vertical: isMobilePortrait ? 24 : 32,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back',
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                color: AppTheme.darkGray,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sign in to your account to continue',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Color(0xFF666666),
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: isMobilePortrait ? 32 : 48),

                    // General Error Message
                    if (_generalError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFF5F5),
                          border: Border.all(
                            color: AppTheme.error.withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppTheme.error,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _generalError!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.error,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isMobilePortrait ? 20 : 24),
                    ],

                    // Email Field
                    CustomTextField(
                      label: 'Email Address',
                      hint: 'Enter your email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                      onChanged: (_) => _clearGeneralError(),
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: Color(0xFFC0C0CC),
                        size: 20,
                      ),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Password Field
                    CustomTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        return null;
                      },
                      onChanged: (_) => _clearGeneralError(),
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: Color(0xFFC0C0CC),
                        size: 20,
                      ),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Color(0xFFC0C0CC),
                          size: 20,
                        ),
                      ),
                    ),
                    SizedBox(height: isMobilePortrait ? 12 : 16),

                    // Forgot Password Link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          // TODO: Navigate to forgot password screen
                        },
                        child: Text(
                          'Forgot Password?',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 24),

                    // Login Button
                    CustomButton(
                      label: 'Sign In',
                      onPressed: _handleLogin,
                      isLoading: authState.isLoading,
                      isEnabled: !authState.isLoading,
                    ),
                    SizedBox(height: isMobilePortrait ? 20 : 28),

                    // Divider
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Color(0xFFE2E2E8),
                            height: 1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'or',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Color(0xFFC0C0CC),
                                ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Color(0xFFE2E2E8),
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isMobilePortrait ? 20 : 28),

                    // Register Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Color(0xFF666666),
                              ),
                        ),
                        GestureDetector(
                          onTap: _handleRegisterTap,
                          child: Text(
                            'Sign Up',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: isMobilePortrait ? 24 : 32),

                    // Terms and Privacy
                    Center(
                      child: Text(
                        'By signing in, you agree to our Terms & Conditions',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Color(0xFFC0C0CC),
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
