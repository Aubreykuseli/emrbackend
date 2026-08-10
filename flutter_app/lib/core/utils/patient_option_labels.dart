import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/core/localization/app_language.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Turns a stored snake/lower-case option value (e.g. "non_binary") into a
/// human-friendly label ("Non Binary") for display in dropdowns and
/// summaries. This is only a *formatting* fallback (title-casing), not a
/// translation — prefer [translatedPatientOption] wherever a translation
/// key exists for the value, so Chichewa mode doesn't fall back to
/// English-only text.
String displayPatientOptionLabel(String value) {
  return value
      .trim()
      .replaceAll('_', ' ')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

/// Maps stored sex/gender/category/region option codes to their
/// [AppStrings] translation keys, so these values are translated in
/// Chichewa mode instead of always rendering as English (raw or
/// title-cased via [displayPatientOptionLabel]).
const Map<String, String> sexLabelKeys = {
  'male': 'sexMale',
  'female': 'sexFemale',
  'intersex': 'sexIntersex',
  'unknown': 'sexUnknown',
};

const Map<String, String> genderIdentityLabelKeys = {
  'man': 'genderMan',
  'woman': 'genderWoman',
  'non_binary': 'genderNonBinary',
  'prefer_not_to_say': 'genderPreferNotToSay',
  'other': 'genderOther',
};

const Map<String, String> categoryLabelKeys = {
  'outpatient': 'categoryOutpatient',
  'inpatient': 'categoryInpatient',
  'student': 'categoryStudent',
  'staff': 'categoryStaff',
  'private': 'categoryPrivate',
  'referred': 'categoryReferred',
  'emergency': 'categoryEmergency',
  'research_participant': 'categoryResearchParticipant',
};

const Map<String, String> regionLabelKeys = {
  'northern': 'regionNorthern',
  'central': 'regionCentral',
  'southern': 'regionSouthern',
};

/// Translates a stored option [value] using [keyMap] (matched
/// case-insensitively), falling back to [displayPatientOptionLabel] for any
/// value without a known translation key (e.g. district names, which are
/// real place names and aren't translated).
String translatedPatientOption(
  WidgetRef ref,
  Map<String, String> keyMap,
  String value,
) {
  if (value.trim().isEmpty) return value;
  final normalized = value.trim().toLowerCase();
  final key = keyMap[normalized];
  if (key == null) return displayPatientOptionLabel(value);
  return AppStrings.t(ref, key);
}

/// Same as [translatedPatientOption] but for contexts without a
/// [WidgetRef] (e.g. PDF generation), where the current [AppLanguage] is
/// already known.
String translatedPatientOptionFor(
  AppLanguage language,
  Map<String, String> keyMap,
  String value,
) {
  if (value.trim().isEmpty) return value;
  final normalized = value.trim().toLowerCase();
  final key = keyMap[normalized];
  if (key == null) return displayPatientOptionLabel(value);
  return AppStrings.of(language, key);
}
