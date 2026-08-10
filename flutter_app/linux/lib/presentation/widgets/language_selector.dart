import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';

/// A small "EN / NY" language switcher, meant to sit in the app's header
/// chrome. It's already wired into every shared shell in this file
/// (`AppHeader`, `AuthShell`, `AuthenticatedShell`), so it shows up on
/// every screen — auth screens and logged-in screens alike — without
/// individual screens needing to add it themselves.
///
/// Tapping it opens a small menu to choose between English and Chichewa;
/// the choice is applied instantly app-wide via `languageProvider` and
/// persisted so it's remembered next time the app opens.
class LanguageSelector extends ConsumerWidget {
  /// Pass `compact: true` on very narrow layouts (e.g. mobile header) to
  /// show just a globe icon + short code instead of the full label too.
  final bool compact;

  const LanguageSelector({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(languageProvider);

    return PopupMenuButton<AppLanguage>(
      tooltip: AppStrings.t(ref, 'selectLanguage'),
      initialValue: current,
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      onSelected: (language) {
        ref.read(languageProvider.notifier).setLanguage(language);
      },
      itemBuilder: (context) => AppLanguage.values
          .map(
            (language) => PopupMenuItem<AppLanguage>(
              value: language,
              height: 38,
              child: Row(
                children: [
                  Icon(
                    language == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: language == current
                        ? AppTheme.primary
                        : AppTheme.inkFaint,
                  ),
                  const SizedBox(width: 8),
                  Text(language.nativeLabel),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language_rounded, size: 16, color: AppTheme.inkMuted),
            const SizedBox(width: 5),
            Text(
              current.shortLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: AppTheme.inkFaint,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
