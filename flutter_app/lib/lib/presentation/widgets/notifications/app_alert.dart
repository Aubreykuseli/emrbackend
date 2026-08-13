import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';

/// ── AppAlert ──────────────────────────────────────────────────────────────
///
/// A themed, animated notification system for the whole app — the native
/// Flutter equivalent of a "SweetAlert"-style library. There is no
/// JavaScript runtime in a Flutter app (no WebView, no DOM), so a literal
/// SweetAlert2/JS port cannot run here; this delivers the same outcome
/// (branded, consistent, polished feedback for every success/error/warning/
/// info moment) using native widgets driven entirely by [AppTheme] —
/// change a color or radius once in config/theme.dart and every alert in
/// the app follows.
///
/// Two surfaces are provided:
///  • [AppAlert.toast]   — a slide-in banner from the top, auto-dismissing.
///    Use for background events: "Status updated", "Checked in", failures
///    that don't block the current screen.
///  • [AppAlert.confirm] — a centered modal dialog with an icon, message,
///    and one or two actions. Use for anything destructive or that needs
///    an explicit decision: "Cancel appointment?", "Discard changes?".
///
/// Both replace ad-hoc `ScaffoldMessenger.of(context).showSnackBar(...)`
/// calls, which previously had inconsistent colors, no icons, and no
/// shared vocabulary between screens.
enum AppAlertType { success, error, warning, info }

class _AlertStyle {
  final Color color;
  final Color tint;
  final IconData icon;
  const _AlertStyle(this.color, this.tint, this.icon);
}

const Map<AppAlertType, _AlertStyle> _styles = {
  AppAlertType.success: _AlertStyle(
      AppTheme.success, AppTheme.successMuted, Icons.check_circle_rounded),
  AppAlertType.error: _AlertStyle(
      AppTheme.error, AppTheme.errorMuted, Icons.error_rounded),
  AppAlertType.warning: _AlertStyle(
      AppTheme.warning, AppTheme.warningMuted, Icons.warning_rounded),
  AppAlertType.info: _AlertStyle(
      AppTheme.accent, AppTheme.accentMuted, Icons.info_rounded),
};

class AppAlert {
  AppAlert._();

  static OverlayEntry? _activeToast;
  static int _toastGeneration = 0;

  // ── Toast (non-blocking banner) ─────────────────────────────────────────

  static void toast(
    BuildContext context,
    String message, {
    AppAlertType type = AppAlertType.info,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    // Only one toast on screen at a time — a new one replaces the old
    // immediately rather than stacking, so rapid status updates (e.g.
    // tapping through several queue actions) never pile up banners.
    _activeToast?.remove();
    final myGeneration = ++_toastGeneration;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _ToastBanner(
        message: message,
        title: title,
        type: type,
        onDismiss: () {
          if (_toastGeneration == myGeneration) {
            entry.remove();
            _activeToast = null;
          }
        },
      ),
    );
    _activeToast = entry;
    overlay.insert(entry);

    SchedulerBinding.instance.addPostFrameCallback((_) {
      Future.delayed(duration, () {
        if (_toastGeneration == myGeneration) {
          entry.remove();
          _activeToast = null;
        }
      });
    });
  }

  static void success(BuildContext context, String message, {String? title}) =>
      toast(context, message, type: AppAlertType.success, title: title);

  static void error(BuildContext context, String message, {String? title}) =>
      toast(context, message, type: AppAlertType.error,
          title: title, duration: const Duration(seconds: 6));

  static void warning(BuildContext context, String message, {String? title}) =>
      toast(context, message, type: AppAlertType.warning, title: title);

  static void info(BuildContext context, String message, {String? title}) =>
      toast(context, message, type: AppAlertType.info, title: title);

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    AppAlertType type = AppAlertType.warning,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (ctx, _, __) => _ConfirmDialog(
        title: title,
        message: message,
        type: type,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
      ),
      transitionBuilder: (ctx, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return Opacity(
          opacity: curved.value,
          child: Transform.scale(
            scale: 0.92 + (0.08 * curved.value),
            child: child,
          ),
        );
      },
    );
    return result ?? false;
  }

  static Future<String?> confirmWithInput(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    String? inputLabel,
    String? inputHint,
    bool isDestructive = false,
  }) async {
    final controller = TextEditingController();
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: Colors.black.withOpacity(0.45),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (ctx, _, __) => _ConfirmDialog(
        title: title,
        message: message,
        type: isDestructive ? AppAlertType.error : AppAlertType.warning,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        inputController: controller,
        inputLabel: inputLabel,
        inputHint: inputHint,
      ),
      transitionBuilder: (ctx, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return Opacity(
          opacity: curved.value,
          child: Transform.scale(
            scale: 0.92 + (0.08 * curved.value),
            child: child,
          ),
        );
      },
    );
    final text = controller.text.trim();
    controller.dispose();
    if (result != true) return null;
    return text;
  }

  static OverlayEntry? _activeLoading;
  static int _loadingGeneration = 0;

  static void loading(BuildContext context, String message,
      {bool barrierDismissible = false}) {
    dismissLoading();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final generation = ++_loadingGeneration;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _LoadingOverlay(
        message: message,
        onDismiss: () {
          if (_loadingGeneration == generation) {
            entry.remove();
            _activeLoading = null;
          }
        },
        barrierDismissible: barrierDismissible,
      ),
    );
    _activeLoading = entry;
    overlay.insert(entry);
  }

  static void dismissLoading() {
    _activeLoading?.remove();
    _activeLoading = null;
    _loadingGeneration++;
  }

  static Future<T> runWithLoading<T>(
    BuildContext context,
    Future<T> Function() operation, {
    String loadingMessage = 'Please wait...',
    String? successMessage,
    String? errorMessage,
    bool showSuccessToast = false,
    bool showErrorToast = true,
  }) async {
    loading(context, loadingMessage);
    try {
      final result = await operation();
      if (showSuccessToast && successMessage != null) {
        success(context, successMessage);
      }
      return result;
    } catch (e) {
      final message = errorMessage ?? _friendlyErrorMessage(e);
      if (showErrorToast) {
        error(context, message, title: 'Error');
      }
      rethrow;
    } finally {
      dismissLoading();
    }
  }

  static String _friendlyErrorMessage(Object error) {
    if (error is NetworkException) return error.message;
    if (error is ValidationException) return error.message;
    return error.toString();
  }

  // ── Loading overlay surface ──────────────────────────────────────────────
}

class _LoadingOverlay extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  final bool barrierDismissible;

  const _LoadingOverlay({
    required this.message,
    required this.onDismiss,
    this.barrierDismissible = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.5),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: barrierDismissible ? onDismiss : null,
              behavior: HitTestBehavior.opaque,
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 42,
                    height: 42,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
    properties.add(DiagnosticsProperty<bool>('barrierDismissible', barrierDismissible));
  }
}

// ── Toast banner widget ──────────────────────────────────────────────────

class _ToastBanner extends StatefulWidget {
  final String message;
  final String? title;
  final AppAlertType type;
  final VoidCallback onDismiss;

  const _ToastBanner({
    required this.message,
    required this.title,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<_ToastBanner> createState() => _ToastBannerState();
}

class _ToastBannerState extends State<_ToastBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _slide = Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final style = _styles[widget.type]!;
    final topInset = MediaQuery.of(context).padding.top;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Align(
          // Compact toast, anchored top-right on wider screens (desktop/web)
          // instead of stretching edge-to-edge; full-width only on phones
          // where there isn't room for anything else anyway.
          alignment: isMobile ? Alignment.topCenter : Alignment.topRight,
          child: SlideTransition(
            position: _slide,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: _dismiss,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) < -150) _dismiss();
                },
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isMobile ? screenWidth - 24 : 340,
                  ),
                  child: Container(
                    margin: EdgeInsets.fromLTRB(
                        12, topInset > 0 ? 8 : 12, 12, 0),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      border: Border(left: BorderSide(color: style.color, width: 3)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: style.tint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(style.icon, size: 13, color: style.color),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.title != null && widget.title!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 1),
                                  child: Text(
                                    widget.title!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.ink,
                                    ),
                                  ),
                                ),
                              Text(
                                widget.message,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.inkMuted,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: _dismiss,
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(Icons.close_rounded,
                                size: 14, color: AppTheme.inkFaint),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Confirm dialog widget ────────────────────────────────────────────────

class _ConfirmDialog extends StatefulWidget {
  final String title;
  final String? message;
  final AppAlertType type;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final TextEditingController? inputController;
  final String? inputLabel;
  final String? inputHint;

  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.type,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.isDestructive,
    this.inputController,
    this.inputLabel,
    this.inputHint,
  });

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  @override
  Widget build(BuildContext context) {
    final style = _styles[widget.type]!;
    final actionColor = widget.isDestructive ? AppTheme.error : AppTheme.primary;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: style.tint, shape: BoxShape.circle),
                  child: Icon(style.icon, size: 30, color: style.color),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.ink),
                ),
                if (widget.message != null && widget.message!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13.5, color: AppTheme.inkMuted, height: 1.45),
                  ),
                ],
                if (widget.inputController != null) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: widget.inputController,
                    maxLines: 2,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: widget.inputLabel,
                      hintText: widget.inputHint,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.inkMuted,
                          side: const BorderSide(color: AppTheme.border),
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(widget.cancelLabel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: actionColor,
                          foregroundColor: AppTheme.white,
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(widget.confirmLabel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}