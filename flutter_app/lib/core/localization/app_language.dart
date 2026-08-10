/// The two languages MustTeach EMR supports: English and Chichewa
/// (the two official languages used across Malawian public services).
///
/// This is intentionally a small, closed enum rather than a free-form
/// locale string — the whole point of this app's localization approach is
/// that every user-facing string has exactly these two translations, no
/// more, no less. If a third language is ever needed, add it here AND to
/// every entry in `AppStrings` (see app_strings.dart).
enum AppLanguage { english, chichewa }

extension AppLanguageX on AppLanguage {
  /// Short key used to look values up in the `AppStrings` dictionaries and
  /// to persist the choice in SharedPreferences.
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.chichewa:
        return 'ny';
    }
  }

  /// Full name, always shown in its own language (so a Chichewa speaker who
  /// doesn't read English can still recognise "Chichewa" in the picker).
  String get nativeLabel {
    switch (this) {
      case AppLanguage.english:
        return 'English';
      case AppLanguage.chichewa:
        return 'Chichewa';
    }
  }

  /// Compact 2-letter label for tight header/toolbar spaces.
  String get shortLabel {
    switch (this) {
      case AppLanguage.english:
        return 'EN';
      case AppLanguage.chichewa:
        return 'NY';
    }
  }

  static AppLanguage fromCode(String? code) {
    switch (code) {
      case 'ny':
        return AppLanguage.chichewa;
      case 'en':
      default:
        return AppLanguage.english;
    }
  }
}
