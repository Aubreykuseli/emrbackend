import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Standardised loading / error / empty messaging, used by both the
/// appointments list and the live queue panel so every "nothing to show"
/// moment on this screen explains itself the same way instead of one
/// panel silently rendering a blank list while the other shows text.
///
/// Usage pattern:
/// ```dart
/// if (isLoading) return const QueueStateMessage.loading('Loading queue…');
/// if (error != null) return QueueStateMessage.error(error, onRetry: _retry);
/// if (items.isEmpty) return QueueStateMessage.empty('No patients in queue');
/// ```
class QueueStateMessage extends ConsumerWidget {
  final IconData icon;
  final Color iconColor;
  final String message;
  final String? hint;
  final VoidCallback? onRetry;
  final bool showSpinner;

  const QueueStateMessage._({
    required this.icon,
    required this.iconColor,
    required this.message,
    this.hint,
    this.onRetry,
    this.showSpinner = false,
  });

  const QueueStateMessage.loading(this.message, {super.key})
      : icon = Icons.hourglass_empty_rounded,
        iconColor = AppTheme.inkFaint,
        hint = null,
        onRetry = null,
        showSpinner = true;

  QueueStateMessage.error(String errorMessage, {super.key, this.onRetry})
      : icon = Icons.error_outline_rounded,
        iconColor = AppTheme.error,
        message = errorMessage,
        hint = null,
        showSpinner = false;

  const QueueStateMessage.empty(this.message, {super.key, this.hint})
      : icon = Icons.inbox_rounded,
        iconColor = AppTheme.inkFaint,
        onRetry = null,
        showSpinner = false;

  const QueueStateMessage.prompt(this.message, {super.key, this.icon = Icons.groups_rounded})
      : iconColor = AppTheme.inkFaint,
        hint = null,
        onRetry = null,
        showSpinner = false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpinner)
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else
              Icon(icon, size: 40, color: iconColor),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: onRetry != null ? AppTheme.error : AppTheme.inkMuted,
                fontSize: 13.5,
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.inkFaint, fontSize: 12),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(AppStrings.t(ref, 'retry')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
