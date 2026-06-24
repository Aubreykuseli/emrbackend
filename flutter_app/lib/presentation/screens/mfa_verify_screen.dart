import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class MFAVerifyScreen extends ConsumerStatefulWidget {
  const MFAVerifyScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MFAVerifyScreen> createState() => _MFAVerifyScreenState();
}

class _MFAVerifyScreenState extends ConsumerState<MFAVerifyScreen> {
  final _mfaCodeController = TextEditingController();
  final _backupCodeController = TextEditingController();
  bool _showBackupCodeField = false;
  String? _generalError;
  int _secondsRemaining = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _mfaCodeController.dispose();
    _backupCodeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 30;
    Future.delayed(const Duration(seconds: 1), _updateTimer);
  }

  void _updateTimer() {
    if (_secondsRemaining > 0) {
      setState(() => _secondsRemaining--);
      Future.delayed(const Duration(seconds: 1), _updateTimer);
    }
  }

  Future<void> _handleVerifyMFA() async {
    if (_mfaCodeController.text.isEmpty) {
      setState(() => _generalError = 'Please enter the 6-digit code');
      return;
    }

    if (!RegExp(r'^[0-9]{6}$').hasMatch(_mfaCodeController.text)) {
      setState(() => _generalError = 'Code must be 6 digits');
      return;
    }

    setState(() => _generalError = null);

    try {
      await ref.read(authProvider.notifier).verifyMFA(
            code: _mfaCodeController.text,
          );

      if (!mounted) return;

      final authState = ref.read(authProvider);
      if (authState.isAuthenticated) {
        AppRoutes.goToHome(context);
      }
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  Future<void> _handleVerifyBackupCode() async {
    if (_backupCodeController.text.isEmpty) {
      setState(() => _generalError = 'Please enter a backup code');
      return;
    }

    setState(() => _generalError = null);

    try {
      await ref.read(authProvider.notifier).verifyMFABackup(
            backupCode: _backupCodeController.text,
          );

      if (!mounted) return;

      final authState = ref.read(authProvider);
      if (authState.isAuthenticated) {
        AppRoutes.goToHome(context);
      }
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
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
        message: 'Verifying code...',
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobilePortrait ? 20 : 40,
                vertical: isMobilePortrait ? 24 : 32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Two-Factor Authentication',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              color: AppTheme.darkGray,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter the code from your authenticator app',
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

                  // Email Display
                  if (authState.pendingEmail != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFF0F7FF),
                        border: Border.all(
                          color: AppTheme.primaryBlue.withOpacity(0.2),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Verification code sent to ${authState.pendingEmail}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.primaryBlue,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: isMobilePortrait ? 20 : 24),

                  if (!_showBackupCodeField) ...[
                    // MFA Code Field
                    CustomTextField(
                      label: 'Authentication Code',
                      hint: '000000',
                      controller: _mfaCodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      showCounter: false,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: Validators.validateMFACode,
                    ),
                    SizedBox(height: isMobilePortrait ? 20 : 28),

                    // Verify Button
                    CustomButton(
                      label: 'Verify Code',
                      onPressed: _handleVerifyMFA,
                      isLoading: authState.isLoading,
                      isEnabled: !authState.isLoading,
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Don't have code link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have your code? ",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Color(0xFF666666),
                              ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() => _showBackupCodeField = true);
                            _backupCodeController.clear();
                          },
                          child: Text(
                            'Use backup code',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Backup Code Field
                    CustomTextField(
                      label: 'Backup Code',
                      hint: 'Enter a backup code',
                      controller: _backupCodeController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Backup code is required';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: isMobilePortrait ? 20 : 28),

                    // Verify Backup Button
                    CustomButton(
                      label: 'Verify Backup Code',
                      onPressed: _handleVerifyBackupCode,
                      isLoading: authState.isLoading,
                      isEnabled: !authState.isLoading,
                    ),
                    SizedBox(height: isMobilePortrait ? 16 : 20),

                    // Back to MFA link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() => _showBackupCodeField = false);
                            _mfaCodeController.clear();
                          },
                          child: Text(
                            '← Back to authentication code',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: isMobilePortrait ? 32 : 48),

                  // Security Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              color: AppTheme.primaryBlue,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Enhanced Security',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AppTheme.darkGray,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'This code helps protect your account from unauthorized access. It expires automatically after each use.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Color(0xFF666666),
                              ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isMobilePortrait ? 32 : 48),

                  // Back to Login
                  Center(
                    child: TextButton(
                      onPressed: () => AppRoutes.goToLogin(context),
                      child: Text(
                        'Back to Login',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryBlue,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
