import 'package:drift/drift.dart';

import '../settings/application/preferences_repository.dart';
import '../settings/domain/shopping_preferences.dart';
import 'app_database.dart';

class DriftPreferencesRepository implements PreferencesRepository {
  DriftPreferencesRepository(this.database);

  final AppDatabase database;

  Future<void> setImportMode(OcrImportMode mode) => database
      .update(database.preferences)
      .write(PreferencesCompanion(ocrImportMode: Value(mode)));

  Future<void> setCheckUpdatesOnStartup(bool enabled) => database
      .update(database.preferences)
      .write(PreferencesCompanion(checkUpdatesOnStartup: Value(enabled)));

  @override
  Stream<ShoppingPreferences> watch() => database
      .select(database.preferences)
      .watchSingle()
      .map(
        (row) => ShoppingPreferences(
          ocrImportMode: row.ocrImportMode,
          autoAssignStores: row.autoAssignStores,
          checkUpdatesOnStartup: row.checkUpdatesOnStartup,
        ),
      );
}
