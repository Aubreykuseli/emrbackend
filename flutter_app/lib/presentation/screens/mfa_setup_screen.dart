import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/core/utils/validators.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/loading_overlay.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MFASetupScreen extends ConsumerStatefulWidget {
  const MFASetupScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MFASetupScreen> createState() => _MFASetupScreenState();
}

class _MFASetupScreenState extends ConsumerState<MFASetupScreen> {
  final _mfaCodeController = TextEditingController();
  String? _qrCode;
  String? _secret;
  List<String> _backupCodes = [];
  bool _backupCodesCopied = false;
  String? _generalError;

  @override
  void initState() {
    super.initState();
    _initializeMFA();
  }

  @override
  void dispose() {
    _mfaCodeController.dispose();
    super.dispose();
  }

  Future<void> _initializeMFA() async {
    try {
      final response = await ref.read(authProvider.notifier).setupMFA();
      setState(() {
        _secret = response.secret;
        _qrCode = response.qrCode;
        _backupCodes = response.backupCodes;
      });
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  Future<void> _handleConfirmMFA() async {
    if (_mfaCodeController.text.isEmpty) {
      setState(() => _generalError = 'Please enter the 6-digit code');
      return;
    }

    if (!RegExp(r'^[0-9]{6}$').hasMatch(_mfaCodeController.text)) {
      setState(() => _generalError = 'Code must be 6 digits');
      return;
    }

    if (_secret == null) {
      setState(() => _generalError = 'MFA setup error, please try again');
      return;
    }

    setState(() => _generalError = null);

    try {
      // TODO: Implement MFA confirmation
      // For now, show success message
      context.showSuccessSnackBar('MFA setup completed!');
      Navigator.of(context).pop();
    } on NetworkException catch (e) {
      setState(() => _generalError = e.message);
    } catch (e) {
      setState(() => _generalError = e.toString());
    }
  }

  void _copyBackupCodes() {
    final codes = _backupCodes.join('\n');
    Clipboard.setData(ClipboardData(text: codes));
    setState(() => _backupCodesCopied = true);
    context.showSuccessSnackBar('Backup codes copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = context.isSmallScreen;
    final isMobilePortrait = context.isPortrait && isSmallScreen;

    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Setup Two-Factor Authentication'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: LoadingOverlay(
        isLoading: authState.isLoading || _secret == null,
        message: 'Setting up MFA...',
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

                  // Step 1: Scan QR Code
                  Text(
                    'Step 1: Scan QR Code',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.darkGray,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Scan this QR code with an authenticator app like Google Authenticator, Microsoft Authenticator, or Authy.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Color(0xFF666666),
                        ),
                  ),
                  SizedBox(height: isMobilePortrait ? 20 : 24),

                  if (_qrCode != null)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color(0xFFE2E2E8),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: QrImage(
                          data: _qrCode!,
                          version: QrVersions.auto,
                          size: 200,
                        ),
                      ),
                    ),

                  SizedBox(height: isMobilePortrait ? 24 : 32),

                  // Or enter manually
                  ExpansionTile(
                    title: Text(
                      'Can\'t scan? Enter manually',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryBlue,
                          ),
                    ),
                    children: [
                      if (_secret != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: SelectableText(
                                  _secret!,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                icon: const Icon(Icons.copy),
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: _secret!));
                                  context.showSuccessSnackBar('Secret key copied');
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: isMobilePortrait ? 24 : 32),

                  // Step 2: Verify Code
                  Text(
                    'Step 2: Verify Code',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.darkGray,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Enter the 6-digit code from your authenticator app to confirm setup.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Color(0xFF666666),
                        ),
                  ),
                  SizedBox(height: isMobilePortrait ? 16 : 20),

                  CustomTextField(
                    label: 'Authentication Code',
                    hint: '000000',
                    controller: _mfaCodeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    showCounter: false,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),

                  SizedBox(height: isMobilePortrait ? 24 : 32),

                  // Step 3: Backup Codes
                  Text(
                    'Step 3: Save Backup Codes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.darkGray,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Save these backup codes in a safe place. You can use them to access your account if you lose your authenticator app.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Color(0xFF666666),
                        ),
                  ),
                  SizedBox(height: isMobilePortrait ? 16 : 20),

                  if (_backupCodes.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF5F5),
                        border: Border.all(
                          color: AppTheme.warning.withOpacity(0.3),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Backup Codes',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: AppTheme.darkGray,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              TextButton(
                                onPressed: _copyBackupCodes,
                                child: Row(
                                  children: [
                                    Icon(
                                      _backupCodesCopied
                                          ? Icons.check
                                          : Icons.content_copy,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(_backupCodesCopied ? 'Copied' : 'Copy'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ..._backupCodes.map(
                            (code) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: SelectableText(
                                code,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  SizedBox(height: isMobilePortrait ? 24 : 32),

                  // Confirm Button
                  CustomButton(
                    label: 'Confirm & Complete Setup',
                    onPressed: _handleConfirmMFA,
                    isLoading: authState.isLoading,
                    isEnabled: !authState.isLoading && _secret != null,
                  ),

                  SizedBox(height: isMobilePortrait ? 16 : 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
