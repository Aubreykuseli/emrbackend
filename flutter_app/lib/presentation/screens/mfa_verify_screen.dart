import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/routes.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart) so it
/// has both an English and Chichewa translation — don't add a new
/// hardcoded `Text('...')` here; add the key to `AppStrings` instead.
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
  int _secondsRemaining = 30;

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
    if (!mounted) return;
    // FIX: this used to stop once _secondsRemaining hit 0 and just sit
    // there forever — TOTP codes roll over every 30s for as long as the
    // user is on this screen, so the countdown needs to keep looping,
    // not run once and die.
    setState(() {
      _secondsRemaining = _secondsRemaining > 0 ? _secondsRemaining - 1 : 30;
    });
    Future.delayed(const Duration(seconds: 1), _updateTimer);
  }

  Future<void> _handleVerifyMFA() async {
    if (_mfaCodeController.text.isEmpty) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'pleaseEnter6DigitCode'));
      return;
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(_mfaCodeController.text)) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'codeMustBe6Digits'));
      return;
    }
    setState(() => _generalError = null);
    try {
      await ref.read(authProvider.notifier).verifyMFA(code: _mfaCodeController.text);
      if (!mounted) return;
      AppRoutes.goToHome(context);
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  Future<void> _handleVerifyBackupCode() async {
    if (_backupCodeController.text.isEmpty) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'pleaseEnterBackupCode'));
      return;
    }
    setState(() => _generalError = null);
    try {
      await ref.read(authProvider.notifier).verifyMFABackup(backupCode: _backupCodeController.text.trim());
      if (!mounted) return;
      AppRoutes.goToHome(context);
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
                      Icons.shield_outlined,
                      color: AppTheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.t(ref, 'twoFactorVerification'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _showBackupCodeField
                        ? AppStrings.t(ref, 'enterBackupCodeToContinue')
                        : AppStrings.t(ref, 'enterAuthCodeFromApp'),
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

            if (!_showBackupCodeField) ...[
              FieldLabel(AppStrings.t(ref, 'authenticationCode')),
              const SizedBox(height: 8),
              CustomTextField(
                label: '',
                hint: '000000',
                controller: _mfaCodeController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                textAlign: TextAlign.center,
                // FIX: same bug as mfa_setup_screen.dart — without this,
                // typing never rebuilds the screen, so the Verify button's
                // isEnabled check (text.length == 6) stays stuck at its
                // initial (empty) evaluation.
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.t(ref, 'expiresInSeconds')
                    .replaceAll('{seconds}', '$_secondsRemaining'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _secondsRemaining < 10 ? AppTheme.error : AppTheme.inkFaint,
                    ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  label: AppStrings.t(ref, 'verifyCode'),
                  onPressed: () => _handleVerifyMFA(),
                  isLoading: authState.isLoading,
                  isEnabled: !authState.isLoading && _mfaCodeController.text.length == 6,
                ),
              ),
              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: () => setState(() => _showBackupCodeField = true),
                  child: Text(AppStrings.t(ref, 'useBackupCodeInstead')),
                ),
              ),
            ] else ...[
              FieldLabel(AppStrings.t(ref, 'backupCode')),
              const SizedBox(height: 8),
              CustomTextField(
                label: '',
                hint: AppStrings.t(ref, 'enterYourBackupCode'),
                controller: _backupCodeController,
                validator: Validators.validateBackupCode,
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  label: AppStrings.t(ref, 'verifyBackupCode'),
                  onPressed: () => _handleVerifyBackupCode(),
                  isLoading: authState.isLoading,
                  isEnabled: !authState.isLoading,
                ),
              ),
              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: () => setState(() => _showBackupCodeField = false),
                  child: Text(AppStrings.t(ref, 'backToAuthCode')),
                ),
              ),
            ],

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
