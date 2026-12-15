import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/gleamlist_app.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';

void main() {
  testWidgets(
    'manual flow keeps input open, shows colored rows and moves purchased items',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final lexicon = ShoppingLexicon.fromJson(
        File('assets/locales/it/shopping.json').readAsStringSync(),
      );
      final repository = DriftShoppingRepository(db, Future.value(lexicon));
      await tester.runAsync(repository.read);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [shoppingRepositoryProvider.overrideWithValue(repository)],
          child: const GleamlistApp(enableScreenshotImport: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aggiungi prodotto'));
      await tester.pumpAndSettle();
      for (final input in ['500 g mozzarella', 'banana']) {
        await tester.enterText(find.byType(TextFormField), input);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<TextFormField>(find.byType(TextFormField))
              .controller!
              .text,
          isEmpty,
        );
      }
      Navigator.of(tester.element(find.byType(TextFormField))).pop();
      await tester.pumpAndSettle();

      expect(find.text('500 g'), findsOneWidget);
      expect(find.text('Ortofrutta'), findsNothing);
      expect(find.text('Latticini, uova e frigo'), findsNothing);
      final banana = find.widgetWithText(ListTile, 'banana');
      final mozzarella = find.widgetWithText(ListTile, 'mozzarella');
      final bananaPaint = tester.widget<Material>(
        find.ancestor(of: banana, matching: find.byType(Material)).first,
      );
      final mozzarellaPaint = tester.widget<Material>(
        find.ancestor(of: mozzarella, matching: find.byType(Material)).first,
      );
      expect(bananaPaint.color, isNot(mozzarellaPaint.color));
      final checkbox = find.descendant(
        of: banana,
        matching: find.byType(Checkbox),
      );
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Prodotti acquistati')).dy,
        lessThan(tester.getTopLeft(banana).dy),
      );
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(find.text('Prodotti acquistati'), findsNothing);
      expect(
        tester.getTopLeft(banana).dy,
        lessThan(tester.getTopLeft(mozzarella).dy),
      );

      await tester.tap(find.text('mozzarella'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nome'),
        'mozzarelle',
      );
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(find.text('mozzarelle'), findsOneWidget);
      await tester.tap(find.text('mozzarelle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();
      expect(find.text('mozzarelle'), findsNothing);
      await tester.tap(find.text('Annulla eliminazione'));
      await tester.pumpAndSettle();
      expect(find.text('mozzarelle'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
