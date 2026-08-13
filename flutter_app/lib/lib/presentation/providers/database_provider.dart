// lib/presentation/providers/database_provider.dart
//
// Singleton AppDatabase instance for the whole app (Riverpod `Provider`,
// not autoDispose — the Drift connection should live for the app's
// lifetime, opened once). Added alongside apiClientProvider/
// secureStorageProvider in auth_provider.dart's "Providers" section, but
// kept in its own file since app_database.dart doesn't belong under auth.
//
// Depends on the `drift`/`drift_flutter` packages being added to
// pubspec.yaml and `app_database.g.dart` being generated via
// `dart run build_runner build --delete-conflicting-outputs` — see
// PHASE2_FLUTTER_SETUP_AND_STATUS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/data/local/app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
