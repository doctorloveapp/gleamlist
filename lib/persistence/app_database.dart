import 'package:drift/drift.dart';

import '../settings/domain/shopping_preferences.dart';
import 'tables/settings_tables.dart';
import 'tables/shopping_tables.dart';
import 'product_duplicates.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Departments,
    Stores,
    ShoppingItems,
    ShoppingStates,
    OcrImportStates,
    Preferences,
    StoreAssociations,
    StoreObservations,
    DepartmentOverrides,
    OcrAliases,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  Future<void> clearImportUndo() =>
      (update(ocrImportStates)..where((row) => row.snapshot.isNotNull())).write(
        const OcrImportStatesCompanion(
          issues: Value(null),
          snapshot: Value(null),
        ),
      );

  // Call inside the same transaction as the mutation using this sequence.
  Future<int> nextShoppingSequence() async {
    final next = (await select(shoppingStates).getSingle()).sequence + 1;
    await update(
      shoppingStates,
    ).write(ShoppingStatesCompanion(sequence: Value(next)));
    return next;
  }

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await batch((batch) {
        batch.insert(
          ocrImportStates,
          const OcrImportStatesCompanion(id: Value(1)),
        );
        batch.insert(
          shoppingStates,
          ShoppingStatesCompanion.insert(sequence: 0),
        );
        batch.insertAll(departments, [
          for (final (position, department) in DepartmentId.values.indexed)
            DepartmentsCompanion.insert(id: department, position: position),
        ]);
        const defaults = ShoppingPreferences();
        batch.insert(
          preferences,
          PreferencesCompanion.insert(
            id: const Value(1),
            ocrImportMode: defaults.ocrImportMode,
            autoAssignStores: defaults.autoAssignStores,
            checkUpdatesOnStartup: Value(defaults.checkUpdatesOnStartup),
          ),
        );
      });
    }),
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || from >= to || to != 5) {
        throw UnsupportedError('Schema $from → $to');
      }
      await transaction(() async {
        if (from == 1) {
          await migrator.createTable(shoppingStates);
          await customStatement(
            'INSERT INTO shopping_states (id, sequence) SELECT 1, '
            'max(coalesce(max(insertion_order), 0), coalesce(max(checked_order), 0)) '
            'FROM shopping_items',
          );
        }
        if (from < 3) {
          await migrator.createTable(ocrImportStates);
          await into(
            ocrImportStates,
          ).insert(const OcrImportStatesCompanion(id: Value(1)));
        }
        if (from < 4) {
          await migrator.addColumn(
            preferences,
            preferences.checkUpdatesOnStartup,
          );
          await update(preferences).write(
            const PreferencesCompanion(checkUpdatesOnStartup: Value(true)),
          );
        }
        await migrator.addColumn(shoppingItems, shoppingItems.purchasedAt);
        await migrator.addColumn(
          shoppingItems,
          shoppingItems.legacyPurchaseTrackedFrom,
        );
        await migrator.addColumn(shoppingItems, shoppingItems.archivedAt);
        await ProductDuplicates(this).repairAll();
      });
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
