import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/ocr/application/amazon_import_service.dart';
import 'package:gleamlist/ocr/application/screenshot_import_controller.dart';
import 'package:gleamlist/ocr/domain/ocr_geometry.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_ocr_repository.dart';
import 'package:gleamlist/persistence/drift_preferences_repository.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/settings/domain/shopping_preferences.dart';

void main() {
  final lexicon = Future.value(
    ShoppingLexicon.fromJson(
      File('assets/locales/it/shopping.json').readAsStringSync(),
    ),
  );
  const partial = [(screenshot: 2, kind: ImportIssueKind.bottom)];

  test(
    'deduplicates across screenshots and completes existing rows in merge and replace',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final shopping = DriftShoppingRepository(db, lexicon);
      final imports = DriftOcrRepository(db, shopping, lexicon);
      await shopping.add('latte');
      await shopping.add('Sale');
      final existing = (await shopping.read()).active.first;
      final service = AmazonImportService(
        lexicon,
        scan: (bytes) async => (
          rows: bytes.first == 1
              ? ['LATTE', 'Tritato', 'Tritato 500g']
              : ['Latte 1 L', 'Tritato 1kg', 'Latte intero'],
          issues: <ImportIssueKind>{},
        ),
      );
      final payload = await service.read([
        XFile.fromData(Uint8List.fromList([1])),
        XFile.fromData(Uint8List.fromList([2])),
      ]);
      final result = await imports.commit(await imports.begin(), payload);
      expect(result.added, 3);
      final merged = (await shopping.read()).active;
      final completed = merged.singleWhere(
        (item) => item.normalizedName == 'latte',
      );
      expect(completed.id, existing.id);
      expect((completed.quantityDecimal, completed.unitId), ('1', 'l'));
      expect(
        merged
            .where((item) => item.normalizedName == 'tritato')
            .map((item) => item.quantityDecimal),
        ['500', '1'],
      );
      await DriftPreferencesRepository(db).setImportMode(OcrImportMode.replace);
      expect((await imports.commit(await imports.begin(), payload)).added, 4);
      expect(
        (await shopping.read()).active.any(
          (item) => item.normalizedName == 'sale',
        ),
        isFalse,
      );
    },
  );

  test('a recovered picker result completes its pending batch once', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final shopping = DriftShoppingRepository(db, lexicon);
    final imports = DriftOcrRepository(db, shopping, lexicon);
    final picker = _RecoveredPicker();
    final controller = ScreenshotImportController(
      imports,
      AmazonImportService(
        lexicon,
        scan: (_) async => (rows: ['Sale'], issues: <ImportIssueKind>{}),
      ),
      picker,
    );
    addTearDown(controller.dispose);
    await imports.begin();
    expect((await controller.recover())?.added, 1);
    expect(await controller.recover(), isNull);
    expect(picker.reads, 1);
    expect((await shopping.read()).active.single.name, 'Sale');
  });

  test(
    'same file in one selection is read once and unread numbers keep picker order',
    () async {
      var scans = 0;
      final service = AmazonImportService(
        lexicon,
        scan: (bytes) async {
          scans++;
          if (bytes[0] == 2) throw const FormatException('unreadable');
          return (
            rows: ['Mozzarelle', 'Mozzarelle', 'Sale'],
            issues: <ImportIssueKind>{},
          );
        },
      );
      final a = XFile.fromData(Uint8List.fromList([1]));
      final b = XFile.fromData(Uint8List.fromList([2]));
      final payload = await service.read([a, a, b]);
      expect(scans, 2);
      expect(payload.rows, ['Mozzarelle', 'Mozzarelle', 'Sale']);
      expect(payload.issues, [
        (screenshot: 3, kind: ImportIssueKind.unreadable),
      ]);
    },
  );

  test(
    'merge protects existing amount and store and never consumes purchased rows',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final shopping = DriftShoppingRepository(db, lexicon);
      final imports = DriftOcrRepository(db, shopping, lexicon);
      await shopping.stores.save('Coop', null);
      final store = (await shopping.stores.read()).single;
      await shopping.add('2 latte');
      await shopping.add('sale');
      final latte = (await shopping.read()).active.first;
      final sale = (await shopping.read()).active.last;
      await shopping.assignStore(latte.id, store.id);
      await shopping.setPurchased(sale.id, true);
      for (var repeat = 0; repeat < 2; repeat++) {
        final result = await imports.commit(
          await imports.begin(),
          const ImportPayload([
            'Latte',
            'Sale',
            'Mozzarelle',
            'Mozzarelle',
          ], []),
        );
        expect(result.added, repeat == 0 ? 2 : 0);
        final list = await shopping.read();
        expect(list.purchased.single.id, sale.id);
        expect(
          list.active.where((row) => row.normalizedName == 'mozzarelle'),
          hasLength(1),
        );
        expect(
          list.active.where((row) => row.normalizedName == 'sale'),
          hasLength(1),
        );
        final existing = list.active.singleWhere((row) => row.id == latte.id);
        expect(existing.quantityDecimal, '2');
        expect(existing.storeId, store.id);
      }
      await imports.commit(
        await imports.begin(),
        const ImportPayload(['500 g latte'], []),
      );
      expect(
        (await shopping.read()).active.where(
          (row) => row.normalizedName == 'latte',
        ),
        hasLength(2),
      );
    },
  );

  test(
    'replace with zero rows preserves state and partial undo is exact across reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gleamlist-import-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('list.sqlite'));
      var db = AppDatabase(NativeDatabase(file));
      addTearDown(() => db.close());
      var shopping = DriftShoppingRepository(db, lexicon);
      var imports = DriftOcrRepository(db, shopping, lexicon);
      await DriftPreferencesRepository(db).setImportMode(OcrImportMode.replace);
      await shopping.stores.save('Coop', null);
      await shopping.add('500 g mozzarella');
      final original = (await shopping.read()).active.single;
      await shopping.assignStore(
        original.id,
        (await shopping.stores.read()).single.id,
      );
      await shopping.setPurchased(original.id, true);
      final snapshot = (await shopping.read()).purchased.single;
      final batch = await imports.begin();
      final result = await imports.commit(
        batch,
        const ImportPayload(['Sale'], partial),
      );
      expect(result.added, 1);
      expect((await shopping.read()).active.single.name, 'Sale');
      expect((await shopping.read()).purchased, isEmpty);
      expect(
        (await imports.commit(
          batch,
          const ImportPayload(['Banane'], []),
        )).changed,
        isFalse,
      );
      await imports.commit(
        await imports.begin(),
        const ImportPayload([], partial),
      );
      expect(await imports.watchIssues().first, partial);
      await db.close();
      db = AppDatabase(NativeDatabase(file));
      shopping = DriftShoppingRepository(db, lexicon);
      imports = DriftOcrRepository(db, shopping, lexicon);
      expect(await imports.watchIssues().first, partial);
      await imports.undoImport();
      expect((await shopping.read()).purchased.single, snapshot);
      expect((await shopping.read()).active, isEmpty);
      expect(await imports.watchIssues().first, isEmpty);
      await imports.commit(
        await imports.begin(),
        const ImportPayload(['Sale'], partial),
      );
      await shopping.add('Pane');
      await imports.undoImport();
      expect(
        (await shopping.read()).active.map((item) => item.name),
        containsAll(['Pane', 'Sale']),
      );
    },
  );

  test(
    'OCR keeps alias correction and applies learned store without adding votes',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final shopping = DriftShoppingRepository(db, lexicon);
      final imports = DriftOcrRepository(db, shopping, lexicon);
      await shopping.stores.save('Lidl', null);
      final store = (await shopping.stores.read()).single;
      for (var i = 0; i < 3; i++) {
        await shopping.add('salmone fresco');
        final row = (await shopping.read()).active.singleWhere(
          (row) => row.storeId == null,
        );
        await shopping.assignStore(row.id, store.id);
        await shopping.setPurchased(row.id, true);
      }
      await shopping.stores.learning.setAutomatic(true);
      await imports.commit(
        await imports.begin(),
        const ImportPayload(['Salmone fresce'], []),
      );
      final typo = (await shopping.read()).active.single;
      await shopping.edit(
        typo,
        (name: 'Salmone fresco', decimal: null, unit: null),
        null,
        rememberOcr: true,
      );
      await shopping.remove(typo.id);
      await imports.commit(
        await imports.begin(),
        const ImportPayload(['Salmone fresce'], []),
      );
      final row = (await shopping.read()).active.single;
      expect(row.name, 'Salmone fresco');
      expect(row.storeId, store.id);
      expect((await shopping.stores.learning.watch().first).single.votes, 3);
    },
  );
}

class _RecoveredPicker extends ImagePicker {
  int reads = 0;

  @override
  Future<LostDataResponse> retrieveLostData() async {
    reads++;
    return LostDataResponse(
      files: [
        XFile.fromData(Uint8List.fromList([1])),
      ],
    );
  }
}
