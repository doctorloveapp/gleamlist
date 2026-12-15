import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/gleamlist_app.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/shopping/presentation/product_editor.dart';
import 'package:gleamlist/shopping/presentation/shopping_row.dart';
import 'package:gleamlist/shopping/presentation/store_choices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final text = FontLoader('Gleamlist Sans')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'));
    await text.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  testWidgets(
    'quick choices disappear on assignment and reappear after saving a removal',
    (tester) async {
      await _open(tester, (repository) => repository.add('500 ml latte'));
      try {
        expect(find.text('Lidl'), findsNothing);
        expect(find.byType(StoreChoices), findsOneWidget);
        await tester.tap(find.byTooltip('Assegna a Lidl'));
        await tester.pumpAndSettle();
        expect(find.text('Lidl'), findsOneWidget);
        expect(find.byType(StoreChoices), findsNothing);

        final editor = find.byType(ProductEditor);
        final save = find.descendant(
          of: editor,
          matching: find.byWidgetPredicate((widget) => widget is FilledButton),
        );
        Finder chip(String name) => find.descendant(
          of: editor,
          matching: find.widgetWithText(ChoiceChip, name),
        );
        await tester.tap(find.text('latte'));
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(chip('Lidl')).selected, isTrue);
        await _preview(tester, 'product-editor');
        await tester.ensureVisible(chip('Coop'));
        await tester.tap(chip('Coop'));
        await tester.pumpAndSettle();
        Navigator.of(tester.element(editor)).pop();
        await tester.pumpAndSettle();
        expect(find.text('Lidl'), findsOneWidget);
        expect(find.text('Coop'), findsNothing);

        await tester.tap(find.text('latte'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(chip('Coop'));
        await tester.tap(chip('Coop'));
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(chip('Coop')).selected, isTrue);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(editor, findsNothing);
        expect(find.text('Coop'), findsOneWidget);
        expect(find.text('Lidl'), findsNothing);
        expect(find.byType(StoreChoices), findsNothing);

        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();
        final bought = tester
            .widget<ShoppingRow>(find.byType(ShoppingRow))
            .item;
        await tester.tap(find.text('latte'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(chip('Nessun supermercato'));
        await tester.tap(chip('Nessun supermercato'));
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
        final restored = tester
            .widget<ShoppingRow>(find.byType(ShoppingRow))
            .item;
        expect(restored.id, bought.id);
        expect(restored.storeId, isNull);
        expect(restored.quantityDecimal, bought.quantityDecimal);
        expect(restored.unitId, bought.unitId);
        expect(restored.departmentId, bought.departmentId);
        expect(restored.checkedOrder, bought.checkedOrder);
        expect(find.text('Prodotti acquistati'), findsOneWidget);
        expect(find.byTooltip('Assegna a Lidl'), findsOneWidget);
      } finally {
        await _unmount(tester);
      }
    },
  );

  testWidgets('learned assignments also suppress the quick choices', (
    tester,
  ) async {
    await _open(tester, (repository) async {
      final store = (await repository.stores.read()).first;
      await repository.stores.learning.pin('it', 'latte', store.id);
      await repository.stores.learning.setAutomatic(true);
      await repository.add('latte');
    });
    expect(find.text('Lidl'), findsOneWidget);
    expect(find.byType(StoreChoices), findsNothing);
    await _unmount(tester);
  });

  testWidgets('settings reorder stores and departments on the same live list', (
    tester,
  ) async {
    await _open(tester, (repository) async {
      final stores = await repository.stores.read();
      for (final product in ['Banana', 'Pane', 'Latte', 'Yogurt']) {
        await repository.add(product);
      }
      final items = {
        for (final item in (await repository.read()).active) item.name: item.id,
      };
      await repository.assignStore(items['Latte']!, stores[0].id);
      await repository.assignStore(items['Yogurt']!, stores[1].id);
    });
    try {
      double top(String title) => tester.getTopLeft(find.text(title)).dy;

      expect(top('Lidl'), lessThan(top('Coop')));
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();
      await _preview(tester, 'settings');
      await tester.tap(find.text('Supermercati'));
      await tester.pumpAndSettle();
      Finder moveUp(String title) => find.descendant(
        of: find.widgetWithText(ListTile, title),
        matching: find.byTooltip('Sposta su'),
      );
      await tester.tap(moveUp('Coop'));
      await tester.pumpAndSettle();
      expect(top('Coop'), lessThan(top('Lidl')));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ordine dei reparti'));
      await tester.pumpAndSettle();
      await tester.tap(moveUp('Pane e forno'));
      await tester.pumpAndSettle();
      expect(top('Pane e forno'), lessThan(top('Ortofrutta')));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(top('Coop'), lessThan(top('Lidl')));
      expect(top('Pane'), lessThan(top('Banana')));
    } finally {
      await _unmount(tester);
    }
  });
}

Future<void> _open(
  WidgetTester tester,
  Future<void> Function(DriftShoppingRepository) setup,
) async {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  final lexicon = ShoppingLexicon.fromJson(
    File('assets/locales/it/shopping.json').readAsStringSync(),
  );
  await tester.runAsync(() async {
    final repository = DriftShoppingRepository(database, Future.value(lexicon));
    await repository.stores.save('Lidl', null);
    await repository.stores.save('Coop', null);
    await setup(repository);
  });
  final repository = DriftShoppingRepository(database, Future.value(lexicon));
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('release-review'),
      child: ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          shoppingRepositoryProvider.overrideWithValue(repository),
        ],
        child: const GleamlistApp(enableScreenshotImport: false),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _preview(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('GLEAMLIST_CAPTURE_SETTINGS')) return;
  final frame = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('release-review')),
  );
  await tester.runAsync(() async {
    final image = await frame.toImage(pixelRatio: 1.5);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = await Directory(
        'build/release-review',
      ).create(recursive: true);
      await File(
        '${directory.path}/$name.png',
      ).writeAsBytes(bytes.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}
