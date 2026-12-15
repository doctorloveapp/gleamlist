import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_preferences_repository.dart';
import 'package:gleamlist/persistence/tables/shopping_tables.dart';
import 'package:gleamlist/settings/domain/shopping_preferences.dart';

import 'generated/schema.dart';

void main() {
  test('the exported v5 schema matches the running database', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await verifier.migrateAndValidate(database, 5);
  });

  test(
    'v3 migration preserves preferences and enables missing update preference',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final fixture = await verifier.schemaAt(3);
      fixture.rawDatabase.execute(
        "INSERT INTO preferences (id, ocr_import_mode, auto_assign_stores) VALUES (1, 'replace', 1)",
      );
      final database = AppDatabase(fixture.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, 5);
      final prefs = await database.select(database.preferences).getSingle();
      expect(prefs.checkUpdatesOnStartup, isTrue);
      expect(prefs.ocrImportMode, OcrImportMode.replace);
      expect(prefs.autoAssignStores, isTrue);
    },
  );

  test(
    'v1 migration keeps the existing shopping and advances the sequence',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final fixture = await verifier.schemaAt(1);
      fixture.rawDatabase.execute(
        "INSERT INTO departments (id, position) VALUES ('fish', 0)",
      );
      fixture.rawDatabase.execute(
        "INSERT INTO shopping_items (id, name, normalized_name, locale, department_id, insertion_order, checked_order) "
        "VALUES ('item', 'Salmone', 'salmone', 'it', 'fish', 4, 12)",
      );
      final database = AppDatabase(fixture.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, 5);
      expect(
        (await database.select(database.shoppingItems).getSingle())
            .checkedOrder,
        12,
      );
      expect(
        (await database.select(database.shoppingStates).getSingle()).sequence,
        12,
      );
    },
  );

  test(
    'v4 consolidates duplicates and preserves distinct quantities',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final fixture = await verifier.schemaAt(4);
      fixture.rawDatabase.execute("""
      INSERT INTO departments (id, position)
        VALUES ('drinks', 0), ('other', 1), ('meat', 2);
      INSERT INTO stores (id, name, normalized_name, position)
        VALUES ('coop', 'Coop', 'coop', 0), ('lidl', 'Lidl', 'lidl', 1);
      INSERT INTO shopping_items (id, name, normalized_name, locale,
        department_id, store_id, insertion_order, checked_order,
        quantity_decimal, unit_id)
        VALUES ('active', 'LATTE', 'latte', 'it', 'drinks',
                'coop', 1, NULL, NULL, NULL),
               ('checked', 'Latte', 'latte', 'it', 'other',
                'lidl', 2, 8, '1', 'l'),
               ('old', 'PANE', 'pane', 'it', 'other',
                NULL, 3, 10, '2', 'pieces'),
               ('new', 'pane', 'pane', 'it', 'other',
                'coop', 4, 12, NULL, NULL),
               ('small', 'Tritato', 'tritato', 'it', 'meat',
                NULL, 5, NULL, '500', 'g'),
               ('large', 'TRITATO', 'tritato', 'it', 'meat',
                'lidl', 6, 14, '1', 'kg');
      INSERT INTO preferences (id, ocr_import_mode, auto_assign_stores,
        check_updates_on_startup) VALUES (1, 'merge', 0, 0);
    """);
      final database = AppDatabase(fixture.newConnection());
      addTearDown(database.close);
      await verifier.migrateAndValidate(database, 5);
      final rows = {
        for (final item in await database.select(database.shoppingItems).get())
          item.id: item,
      };
      expect(rows.keys, unorderedEquals(['active', 'new', 'small', 'large']));
      final active = rows['active']!;
      expect((active.quantityDecimal, active.unitId), ('1', 'l'));
      expect(
        (active.departmentId, active.storeId),
        (DepartmentId.drinks, 'coop'),
      );
      expect(active.checkedOrder, isNull);
      final recent = rows['new']!;
      expect((recent.checkedOrder, recent.quantityDecimal), (12, '2'));
      expect(recent.purchasedAt, isNull);
      expect(recent.legacyPurchaseTrackedFrom, isNull);
      expect(
        (await database.select(database.preferences).getSingle())
            .checkUpdatesOnStartup,
        isFalse,
      );
    },
  );

  test(
    'a fresh database seeds one preferences row and the global order',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      final preferences = await DriftPreferencesRepository(
        database,
      ).watch().first;
      expect(preferences.ocrImportMode, OcrImportMode.merge);
      expect(preferences.autoAssignStores, isFalse);
      expect(preferences.checkUpdatesOnStartup, isTrue);

      final departments = await (database.select(
        database.departments,
      )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
      expect(departments.map((row) => row.id), DepartmentId.values);
      expect(departments.last.id, DepartmentId.other);
      expect(await database.select(database.shoppingItems).get(), isEmpty);
    },
  );

  test(
    'reopen preserves store, logo, checked item, and updated preferences',
    () async {
      final directory = await Directory.systemTemp.createTemp('gleamlist-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('shopping.sqlite'));
      final database = AppDatabase(NativeDatabase(file));
      try {
        await database.transaction(() async {
          await database.into(database.stores).insert(_store);
          await database.into(database.shoppingItems).insert(_item);
          await database
              .update(database.preferences)
              .write(
                const PreferencesCompanion(
                  ocrImportMode: Value(OcrImportMode.replace),
                  autoAssignStores: Value(true),
                ),
              );
        });
      } finally {
        await database.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final restored = await reopened
          .select(reopened.shoppingItems)
          .getSingle();
      expect(restored.id, 'item');
      expect(restored.storeId, 'store');
      expect(restored.quantityDecimal, '2');
      expect(restored.insertionOrder, 4);
      expect(restored.checkedOrder, 7);
      expect(restored.departmentId, DepartmentId.fish);
      expect((await reopened.select(reopened.stores).getSingle()).logo, [
        1,
        2,
        3,
      ]);
      expect(
        (await reopened.select(reopened.preferences).getSingle()).ocrImportMode,
        OcrImportMode.replace,
      );
    },
  );

  test(
    'rollback restores references and committed removal preserves the item',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await database.into(database.stores).insert(_store);
      await database.into(database.shoppingItems).insert(_item);

      await expectLater(
        database.transaction(() async {
          await database.delete(database.stores).go();
          throw StateError('Abort after store removal');
        }),
        throwsStateError,
      );
      expect(
        (await database.select(database.shoppingItems).getSingle()).storeId,
        'store',
      );

      await database.delete(database.stores).go();
      final preserved = await database
          .select(database.shoppingItems)
          .getSingle();
      expect(preserved.storeId, isNull);
      expect(preserved.checkedOrder, 7);
      expect(preserved.quantityDecimal, '2');
    },
  );
}

final _store = StoresCompanion.insert(
  id: 'store',
  name: 'Supermercato',
  normalizedName: 'supermercato',
  position: 0,
  logo: Value(Uint8List.fromList([1, 2, 3])),
);

final _item = ShoppingItemsCompanion.insert(
  id: 'item',
  name: 'Salmone fresco',
  normalizedName: 'salmone fresco',
  locale: 'it',
  departmentId: DepartmentId.fish,
  storeId: const Value('store'),
  quantityDecimal: const Value('2'),
  insertionOrder: 4,
  checkedOrder: const Value(7),
);
