import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';

const String _prefsKey = 'app_language_code';

/// Holds the app's currently selected language (English or Chichewa) and
/// persists the choice to disk so it survives app restarts.
///
/// Read it with `ref.watch(languageProvider)` anywhere a widget needs to
/// react to the current language, and change it with
/// `ref.read(languageProvider.notifier).setLanguage(AppLanguage.chichewa)`
/// (the `LanguageSelector` widget in
/// `presentation/widgets/language_selector.dart` already wires this up —
/// screens shouldn't need to call this directly).
class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.english) {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefsKey);
      if (savedCode != null) {
        state = AppLanguageX.fromCode(savedCode);
      }
    } catch (_) {
      // If prefs aren't available for some reason, just keep the default
      // (English) rather than crashing the app over a language setting.
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (state == language) return;
    state = language;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, language.code);
    } catch (_) {
      // Non-fatal — the language still applies for this session even if it
      // couldn't be persisted.
    }
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>(
  (ref) => LanguageNotifier(),
);
