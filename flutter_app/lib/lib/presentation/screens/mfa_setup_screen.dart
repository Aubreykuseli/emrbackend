import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/utils/extensions.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/custom_button.dart';
import 'package:mustteach_emr/presentation/widgets/custom_text_field.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// NOTE: every user-facing string on this screen goes through
/// `AppStrings.t(ref, 'key')` (see core/localization/app_strings.dart) so it
/// has both an English and Chichewa translation — don't add a new
/// hardcoded `Text('...')` here; add the key to `AppStrings` instead.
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
    // FIX: calling the notifier synchronously here throws
    // "Tried to modify a provider while the widget tree was building" —
    // setupMFA()'s first line sets provider state before its first
    // `await`, which still runs inside initState's call stack.
    // Future.microtask defers it to right after this frame finishes
    // building, which is what Riverpod requires.
    Future.microtask(_initializeMFA);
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
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'pleaseEnter6DigitCode'));
      return;
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(_mfaCodeController.text)) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'codeMustBe6Digits'));
      return;
    }
    if (_secret == null) {
      setState(() => _generalError = AppStrings.of(ref.read(languageProvider), 'mfaSetupErrorRetry'));
      return;
    }
    setState(() => _generalError = null);
    try {
      await ref.read(authProvider.notifier).confirmMFASetup(
        secret: _secret!,
        code: _mfaCodeController.text,
      );
      if (!mounted) return;
      AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'mfaSetupCompleted'));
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
    AppAlert.success(context, AppStrings.of(ref.read(languageProvider), 'backupCodesCopiedClipboard'));
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return AuthenticatedShell(
      activeNav: 'profile',
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
        top: false,
        child: _secret == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _generalError != null
                    ? [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: ErrorBanner(message: _generalError!),
                        ),
                        const SizedBox(height: 14),
                        CustomButton(
                          label: AppStrings.t(ref, 'retry'),
                          onPressed: () {
                            setState(() => _generalError = null);
                            _initializeMFA();
                          },
                        ),
                      ]
                    : [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.t(ref, 'settingUpMfa'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
              ),
            )
          : SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 820, minWidth: 0),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(0),
                border: Border.all(color: AppTheme.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, size: 20),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          AppStrings.t(ref, 'twoFactorAuthentication'),
                          style: Theme.of(context).textTheme.headlineSmall,
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  if (_generalError != null) ...[
                    ErrorBanner(message: _generalError!),
                    const SizedBox(height: 10),
                  ],

                  // Steps 1–3: two columns on wide screens (scan on the
                  // left, verify + backup codes on the right) so the card
                  // doesnt turn into one very long scroll — falls back to
                  // stacked single-column below ~640px (phones/narrow web).
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final scanColumn = _buildScanColumn(context);
                      final verifyColumn = _buildVerifyColumn(context);
                      if (constraints.maxWidth >= 640) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: scanColumn),
                            const SizedBox(width: 28),
                            Expanded(child: verifyColumn),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          scanColumn,
                          const SizedBox(height: 18),
                          verifyColumn,
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 18),

                  CustomButton(
                    label: AppStrings.t(ref, 'confirmCompleteSetup'),
                    onPressed: () => _handleConfirmMFA(),
                    isLoading: authState.isLoading,
                    isEnabled:
                        !authState.isLoading && _secret != null && _mfaCodeController.text.length == 6,
                  ),
                ],
              ),
            ),
          ),
        ),
          ),
          ),
        ],
      ),
    );
  }


  /// Step 1: QR code + manual-entry fallback.
  Widget _buildScanColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(context, '1', AppStrings.t(ref, 'scanQrCode')),
        const SizedBox(height: 10),
        Text(
          AppStrings.t(ref, 'scanQrInstructions'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),

        if (_qrCode != null)
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border, width: 1),
                borderRadius: BorderRadius.circular(0),
                color: AppTheme.surface,
              ),
              child: QrImageView(
                data: _qrCode!,
                version: QrVersions.auto,
                size: (context.screenWidth - 100).clamp(140, 220),
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppTheme.ink),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square, color: AppTheme.ink),
              ),
            ),
          ),

        const SizedBox(height: 10),

        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: EdgeInsets.zero,
          title: Text(
            AppStrings.t(ref, 'cantScanEnterManually'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.accent,
                  fontWeight: FontWeight.w600,
                ),
          ),
          children: [
            const SizedBox(height: 10),
            if (_secret != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.canvas,
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        _secret!,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: AppTheme.ink,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _secret!));
                        AppAlert.success(context, AppStrings.t(ref, 'keyCopied'));
                      },
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Step 2 (verify code) + Step 3 (backup codes).
  Widget _buildVerifyColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(context, '2', AppStrings.t(ref, 'verifyCode')),
        const SizedBox(height: 10),
        Text(
          AppStrings.t(ref, 'enterAuthCodeFromApp'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),

        FieldLabel(AppStrings.t(ref, 'authenticationCode')),
        const SizedBox(height: 8),
        CustomTextField(
          label: '',
          hint: '000000',
          controller: _mfaCodeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          showCounter: false,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          // FIX: nothing was wired to rebuild the screen as the user
          // typed, so the Confirm buttons `isEnabled` check (text.length
          // == 6) was only ever evaluated against the empty initial
          // value — the button stayed disabled even with a valid code
          // entered. setState(() {}) just forces a rebuild to
          // re-evaluate that check.
          onChanged: (_) => setState(() {}),
        ),

        const SizedBox(height: 18),

        _buildStepHeader(context, '3', AppStrings.t(ref, 'saveBackupCodesStep')),
        const SizedBox(height: 10),
        Text(
          AppStrings.t(ref, 'saveBackupCodesInstructions'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),

        if (_backupCodes.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryMuted,
              border: Border.all(color: AppTheme.primary.withOpacity(0.25), width: 1),
              borderRadius: BorderRadius.circular(0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.t(ref, 'backupCodesLabel'),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    TextButton.icon(
                      onPressed: _copyBackupCodes,
                      icon: Icon(
                        _backupCodesCopied ? Icons.check_circle : Icons.content_copy,
                        size: 16,
                        color: AppTheme.accent,
                      ),
                      label: Text(
                          _backupCodesCopied
                              ? AppStrings.t(ref, 'copied')
                              : AppStrings.t(ref, 'copyAll'),
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  // Two-across grid instead of one code per line — halves
                  // the vertical space ten backup codes used to take.
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: _backupCodes
                        .asMap()
                        .entries
                        .map((e) => SizedBox(
                              width: 140,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${e.key + 1}.',
                                      style: const TextStyle(fontSize: 12, color: AppTheme.inkFaint)),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: SelectableText(
                                      e.value,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12.5,
                                        color: AppTheme.ink,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStepHeader(BuildContext context, String step, String title) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(0),
          ),
          child: Center(
            child: Text(step,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 14.5)),
      ],
    );
  }
}