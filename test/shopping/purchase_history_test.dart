import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/gleamlist_app.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/ocr/domain/ocr_geometry.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_ocr_repository.dart';
import 'package:gleamlist/persistence/drift_preferences_repository.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/persistence/tables/shopping_tables.dart';
import 'package:gleamlist/settings/domain/shopping_preferences.dart';

void main() {
  final lexicon = Future.value(
    ShoppingLexicon.fromJson(
      File('assets/locales/it/shopping.json').readAsStringSync(),
    ),
  );
  late DateTime now;
  late AppDatabase db;
  late DriftShoppingRepository shopping;

  setUp(() {
    now = DateTime.utc(2026, 12, 15, 10);
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    shopping = DriftShoppingRepository(db, lexicon, now: () => now);
  });

  Future<String> purchase(String name) async {
    await shopping.add(name);
    final key = productKey((await shopping.parse(name)).name);
    final item = (await shopping.read()).active.singleWhere(
      (row) => row.normalizedName == key,
    );
    await shopping.setPurchased(item.id, true);
    return item.id;
  }

  test(
    'archives at seven days and restarts the clock on a new check',
    () async {
      final id = await purchase('Latte 1 L');
      final firstPurchase = now;
      expect(
        (await shopping.read()).purchased.single.purchasedAt!.toUtc(),
        now,
      );
      now = firstPurchase.add(const Duration(days: 6, hours: 23, minutes: 59));
      await shopping.refreshPurchaseHistory();
      expect((await shopping.read()).history, isEmpty);
      await shopping.setPurchased(id, false);
      expect((await shopping.read()).active.single.purchasedAt, isNull);
      await shopping.setPurchased(id, true);
      final secondPurchase = now;
      now = firstPurchase.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      expect((await shopping.read()).purchased.single.id, id);
      now = secondPurchase.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      final list = await shopping.read();
      expect(list.purchased, isEmpty);
      expect(list.history.single.purchasedAt!.toUtc(), secondPurchase);
      expect(list.history.single.id, id);
      expect(
        await shopping.addProduct(await shopping.parse(' lAtTe ')),
        ProductWrite.updated,
      );
      final reactivated = await shopping.read();
      expect(reactivated.history, isEmpty);
      expect(reactivated.active.single.id, id);
      expect(reactivated.active.single.quantityDecimal, '1');
    },
  );

  test(
    'legacy purchases age from first launch without a purchase date',
    () async {
      await db
          .into(db.shoppingItems)
          .insert(
            ShoppingItemsCompanion.insert(
              id: 'legacy',
              name: 'Pane',
              normalizedName: 'pane',
              locale: 'it',
              departmentId: DepartmentId.bakery,
              insertionOrder: 1,
              checkedOrder: const Value(2),
            ),
          );
      final firstLaunch = now;
      await shopping.refreshPurchaseHistory();
      final legacy = (await shopping.read()).purchased.single;
      expect(legacy.purchasedAt, isNull);
      expect(legacy.legacyPurchaseTrackedFrom!.toUtc(), firstLaunch);
      now = firstLaunch.add(const Duration(days: 6));
      await shopping.refreshPurchaseHistory();
      expect((await shopping.read()).purchased.single, legacy);
      now = firstLaunch.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      expect((await shopping.read()).history.single.purchasedAt, isNull);
    },
  );

  test(
    'OCR Replace touches active rows and reactivates matched purchases',
    () async {
      final archived = await purchase('Latte 1 L');
      final archivedUntouched = await purchase('Riso');
      now = now.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      final purchased = await purchase('Sale');
      final purchasedUntouched = await purchase('Pane');
      await shopping.add('Banana');
      final imports = DriftOcrRepository(db, shopping, lexicon);
      await DriftPreferencesRepository(db).setImportMode(OcrImportMode.replace);

      await imports.commit(
        await imports.begin(),
        const ImportPayload(['LATTE', 'Sale', 'sale', 'Pasta'], []),
      );

      final list = await shopping.read();
      expect(
        list.active.map((row) => row.normalizedName),
        unorderedEquals(['latte', 'sale', 'pasta']),
      );
      final latte = list.active.singleWhere((row) => row.id == archived);
      expect((latte.quantityDecimal, latte.unitId), ('1', 'l'));
      expect(
        list.active.singleWhere((row) => row.id == purchased).checkedOrder,
        isNull,
      );
      expect(list.purchased.single.id, purchasedUntouched);
      expect(list.history.single.id, archivedUntouched);
    },
  );

  test(
    'a generic match does not affect distinct quantities across states',
    () async {
      final archived = await purchase('Tritato 500 g');
      now = now.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      final purchased = await purchase('Tritato 1 kg');
      expect(
        await shopping.addProduct(await shopping.parse('TRITATO')),
        ProductWrite.unchanged,
      );
      final imports = DriftOcrRepository(db, shopping, lexicon);
      await imports.commit(
        await imports.begin(),
        const ImportPayload(['tritato'], []),
      );
      final list = await shopping.read();
      expect(list.active, isEmpty);
      expect(list.purchased.single.id, purchased);
      expect(list.history.single.id, archived);
    },
  );

  test(
    'history batch changes only selected rows and casts no learning votes',
    () async {
      await shopping.stores.save('Coop', null);
      final store = (await shopping.stores.read()).single;
      final latte = await purchase('Latte 1 L');
      await shopping.assignStore(latte, store.id);
      final sale = await purchase('Sale');
      final pane = await purchase('Pane');
      final riso = await purchase('Riso');
      now = now.add(const Duration(days: 7));
      await shopping.refreshPurchaseHistory();
      final recent = await purchase('Farina');
      final votes = await db.select(db.storeObservations).get();
      expect((await shopping.read()).history.map((row) => row.id), [
        riso,
        pane,
        sale,
        latte,
      ]);

      await shopping.importHistory({latte, sale, recent});
      await shopping.deleteHistory({pane, riso, recent, latte});
      final list = await shopping.read();
      expect(
        list.active.map((item) => item.id),
        unorderedEquals([latte, sale]),
      );
      expect(
        list.active.singleWhere((item) => item.id == latte).storeId,
        store.id,
      );
      expect(list.purchased.single.id, recent);
      expect(list.history, isEmpty);
      expect(await db.select(db.storeObservations).get(), votes);
    },
  );

  testWidgets('empty Home opens history and supports batch actions', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final name in ['Pane', 'Sale', 'Riso', 'Latte']) {
        await purchase(name);
      }
    });
    now = now.add(const Duration(days: 7));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [shoppingRepositoryProvider.overrideWithValue(shopping)],
        child: const GleamlistApp(enableScreenshotImport: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('La lista è vuota.'), findsOneWidget);
    await tester.tap(find.text('Storico acquisti'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Latte')).dy,
      lessThan(tester.getTopLeft(find.text('Pane')).dy),
    );
    final selectAll = find.widgetWithText(CheckboxListTile, 'Seleziona tutti');
    await tester.tap(selectAll);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(selectAll).value, isTrue);
    await tester.tap(find.text('Pane'));
    await tester.tap(find.text('Sale'));
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(selectAll).value, isNull);
    await tester.tap(find.text('Elimina'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminare gli acquisti selezionati?'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Latte'), findsOneWidget);
    await tester.tap(find.text('Elimina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elimina').last);
    await tester.pumpAndSettle();
    expect(find.text('Latte'), findsNothing);
    expect(find.text('Riso'), findsNothing);
    await tester.tap(selectAll);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(selectAll).value, isTrue);
    await tester.tap(selectAll);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(selectAll).value, isFalse);
    await tester.tap(selectAll);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importa'));
    await tester.pumpAndSettle();
    expect(find.text('Lo storico acquisti è vuoto.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Pane'), findsOneWidget);
    expect(find.text('Sale'), findsOneWidget);
    expect(find.text('Storico acquisti'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('archives expired purchases on launch and on resume', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await purchase('Pane');
      now = now.add(const Duration(days: 6));
      await purchase('Latte');
      now = now.add(const Duration(days: 1));
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [shoppingRepositoryProvider.overrideWithValue(shopping)],
        child: const GleamlistApp(enableScreenshotImport: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pane'), findsNothing);
    expect(find.text('Latte'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    now = now.add(const Duration(days: 6));
    await tester.pumpAndSettle();
    expect(find.text('Latte'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('La lista è vuota.'), findsOneWidget);
    await tester.tap(find.text('Storico acquisti'));
    await tester.pumpAndSettle();
    expect(find.text('Pane'), findsOneWidget);
    expect(find.text('Latte'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
