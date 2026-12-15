import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/app/gleamlist_app.dart';
import 'package:gleamlist/app/providers.dart';
import 'package:gleamlist/design_system/gleamlist_theme.dart';
import 'package:gleamlist/l10n/generated/app_localizations.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/tables/shopping_tables.dart';
import 'package:gleamlist/settings/presentation/about_page.dart';
import 'package:gleamlist/shopping/domain/shopping_list_projection.dart';
import 'package:gleamlist/shopping/presentation/shopping_row.dart';

const _capture = ValueKey('preview');
const _a = Store(id: 'lidl', name: 'Lidl', normalizedName: 'lidl', position: 0);
const _b = Store(id: 'coop', name: 'Coop', normalizedName: 'coop', position: 1);
final _items = [
  _row(1, 'Limoni', DepartmentId.produce, quantity: '3', unit: 'pieces'),
  _row(
    2,
    'Salmone fresco',
    DepartmentId.fish,
    store: _a.id,
    quantity: '500',
    unit: 'g',
  ),
  _row(3, 'Pasta integrale', DepartmentId.pantry, store: _a.id),
  _row(4, 'Pane ai cereali', DepartmentId.bakery, store: _b.id),
  _row(
    5,
    'Yogurt naturale',
    DepartmentId.dairyEggsAndChilled,
    store: _b.id,
    quantity: '2',
    unit: 'pieces',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader('Gleamlist Sans')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'));
    await fonts.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  testWidgets('generates three real Flutter interface previews', (
    tester,
  ) async {
    final db = await _database(tester);
    final states = StreamController<ShoppingListProjection>();
    addTearDown(states.close);
    _screenSize(
      tester,
      const Size(404, 856),
      padding: const FakeViewPadding(top: 18, bottom: 12),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    states.add(_list([], stores: []));
    await _app(tester, db, states.stream);
    expect(find.text('La lista è vuota.'), findsOneWidget);
    await _png(tester, 'lista-vuota');

    states.add(_list(_items));
    await tester.pumpAndSettle();
    expect(find.text('Lidl'), findsOneWidget);
    expect(find.text('Coop'), findsOneWidget);
    expect(find.text('Ortofrutta'), findsNothing);
    await _png(tester, 'supermercati');

    states.add(
      _list([
        _items[0],
        _items[1],
        _items[3],
        _items[2].copyWith(checkedOrder: const Value(8)),
        _items[4].copyWith(checkedOrder: const Value(7)),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Prodotti acquistati'), findsOneWidget);
    expect(
      tester.widgetList<Checkbox>(find.byType(Checkbox)).where((c) => c.value!),
      hasLength(2),
    );
    await _png(tester, 'prodotti-acquistati');
    await _unmount(tester);
  });

  testWidgets(
    'large text and high contrast keep targets usable on a narrow phone',
    (tester) async {
      final db = await _database(tester);
      _screenSize(tester, const Size(320, 680));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(
            highContrast: true,
            disableAnimations: true,
          );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final handle = tester.ensureSemantics();
      await _app(
        tester,
        db,
        Stream.value(
          _list([
            _row(
              1,
              'Confezione di passata di pomodoro biologica',
              DepartmentId.pantry,
            ),
            _items[1],
            _items[2],
            _items[4].copyWith(checkedOrder: const Value(6)),
          ]),
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.text('Condividi PDF'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
      await _unmount(tester);
    },
  );

  testWidgets('virtualizes long lists and retains focus on visible reorders', (
    tester,
  ) async {
    final db = await _database(tester);
    final states = StreamController<ShoppingListProjection>();
    addTearDown(states.close);
    _screenSize(tester, const Size(404, 856));
    final item = _items.first;
    states.add(_list(_items.take(3).toList()));
    await _app(tester, db, states.stream);
    final row = find.byKey(ValueKey(item.id));
    final checkbox = find.descendant(of: row, matching: find.byType(Checkbox));
    final focus = tester.widget<Checkbox>(checkbox).focusNode!;
    focus.requestFocus();
    await tester.pumpAndSettle();
    final changed = item.copyWith(checkedOrder: const Value(8));
    states.add(_list([changed, ..._items.skip(1).take(2)]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 24));
    expect(tester.widget<Checkbox>(checkbox).value, isTrue);
    expect(tester.widget<Checkbox>(checkbox).focusNode, same(focus));
    expect(focus.hasFocus, isTrue);
    expect(
      find.descendant(of: row, matching: find.byType(Opacity)),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: row, matching: find.byType(Opacity)),
      findsNothing,
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    states.add(
      _list([
        item.copyWith(storeId: const Value('lidl')),
        ..._items.skip(1).take(2),
      ]),
    );
    await tester.pump();
    expect(
      find.descendant(of: row, matching: find.byType(Opacity)),
      findsNothing,
    );
    await tester.pumpAndSettle();

    states.add(
      _list([
        for (var index = 0; index < 500; index++)
          _row(
            100 + index,
            'Prodotto ${index.toString().padLeft(3, '0')}',
            DepartmentId.pantry,
          ),
      ], stores: []),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ShoppingRow).evaluate().length, lessThan(40));
    await tester.drag(find.byType(ListView), const Offset(0, -490));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  testWidgets('Info preserves portrait proportions at two densities', (
    tester,
  ) async {
    for (final ratio in [1.0, 3.0]) {
      tester.view.devicePixelRatio = ratio;
      tester.view.physicalSize = Size(340 * ratio, 700 * ratio);
      await tester.pumpWidget(
        MaterialApp(
          theme: gleamlistLightTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AboutPage(),
        ),
      );
      await tester.pumpAndSettle();
      final portrait = find.byWidgetPredicate(
        (widget) =>
            widget is Image && widget.semanticLabel == 'Ritratto di Dan King',
      );
      final size = tester.getSize(portrait);
      expect(size.width, size.height);
      expect(tester.widget<Image>(portrait).fit, BoxFit.contain);
      expect(find.text('Dan King'), findsOneWidget);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Info shows the installed version without its build number', (
    tester,
  ) async {
    const channel = MethodChannel('com.danilo.gleamlist/repository');
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return call.method == 'installedVersion' ? '1.2.1+11' : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        theme: gleamlistLightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AboutPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gleamlist Ver 1.2.1'), findsOneWidget);
    final link = find.text('Repository GitHub');
    expect(find.text('github.com/doctorloveapp/gleamlist'), findsOneWidget);
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(calls, ['installedVersion', 'open']);
  });

  test(
    'ordinary text, controls and dividers have readable tonal separation',
    () {
      const style = GleamStyle();
      double contrast(Color first, Color second) {
        final a = first.computeLuminance();
        final b = second.computeLuminance();
        return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
      }

      for (final id in DepartmentId.values) {
        expect(contrast(style.ink, style.department(id)), greaterThan(4.5));
        expect(
          contrast(style.secondary, style.department(id)),
          greaterThan(4.5),
        );
        expect(contrast(style.outline, style.department(id)), greaterThan(3));
      }
      expect(contrast(Colors.white, style.action), greaterThan(4.5));
    },
  );
}

Future<AppDatabase> _database(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.runAsync(() => db.select(db.ocrImportStates).getSingle());
  return db;
}

Future<void> _app(
  WidgetTester tester,
  AppDatabase db,
  Stream<ShoppingListProjection> state,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _capture,
      child: ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          shoppingListProvider.overrideWith((_) => state),
          importIssuesProvider.overrideWith((_) => Stream.value([])),
        ],
        child: const GleamlistApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 1));
}

void _screenSize(
  WidgetTester tester,
  Size size, {
  FakeViewPadding padding = const FakeViewPadding(),
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = padding;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetPadding);
}

Future<void> _png(WidgetTester tester, String filename) async {
  final locator = find.byWidgetPredicate(
    (widget) => widget is Image && widget.excludeFromSemantics,
  );
  await tester.runAsync(() async {
    await precacheImage(
      tester.widget<Image>(locator.first).image,
      tester.element(locator.first),
    );
  });
  await tester.pumpAndSettle();
  final render = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capture),
  );
  await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: 2);
    try {
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      final directory = await Directory(
        'output/previews',
      ).create(recursive: true);
      await File(
        '${directory.path}/$filename.png',
      ).writeAsBytes(data.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

ShoppingListProjection _list(
  List<ShoppingItem> rows, {
  List<Store> stores = const [_a, _b],
}) => ShoppingListProjection(
  rows,
  [
    for (final id in DepartmentId.values)
      Department(id: id, position: id.index),
  ],
  false,
  stores: stores,
);

ShoppingItem _row(
  int id,
  String label,
  DepartmentId department, {
  String? store,
  String? quantity,
  String? unit,
}) => ShoppingItem(
  id: 'preview-$id',
  name: label,
  normalizedName: label.toLowerCase(),
  locale: 'it',
  departmentId: department,
  insertionOrder: id,
  storeId: store,
  quantityDecimal: quantity,
  unitId: unit,
  source: ShoppingItemSource.manual,
);
