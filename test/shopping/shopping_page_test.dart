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
    'manual editing returns to the list and deletion offers a five-second undo',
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
      expect(find.text('Storico acquisti'), findsNothing);
      expect(find.text('Annulla eliminazione'), findsNothing);

      for (final (index, input) in [
        'mozzarella 500g',
        'banana',
        'MOZZARELLA',
      ].indexed) {
        await tester.tap(find.text('Aggiungi prodotto'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, input);
        if (index == 1) {
          await tester.tap(find.text('Aggiungi prodotto').last);
        } else {
          await tester.testTextInput.receiveAction(TextInputAction.done);
        }
        await tester.pumpAndSettle();
        expect(find.byType(TextFormField), findsNothing);
      }
      expect(find.text('Prodotto già in lista'), findsOneWidget);
      await tester.tap(find.text('Aggiungi prodotto'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'banana 2 pezzi',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Prodotto aggiornato'), findsOneWidget);
      expect(find.text('2 pezzi'), findsOneWidget);

      await tester.tap(find.text('Aggiungi prodotto'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, '450');
      await tester.enterText(find.byType(TextFormField).first, 'Tritato 500g');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('diversa da quella nei campi'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).last)
            .controller!
            .text,
        '450',
      );
      await tester.enterText(find.byType(TextFormField).first, 'Tritato');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);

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
      await tester.tap(find.text('mozzarelle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('Annulla eliminazione'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Annulla eliminazione'), findsNothing);
      expect(find.text('mozzarelle'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
