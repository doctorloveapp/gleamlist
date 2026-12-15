import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_settings_backup_repository.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/settings_backup/settings_backup_codec.dart';
import 'package:image/image.dart' as image;

const _fixture = 'test/settings_backup/fixtures/settings-v1.json';
const _first = '00000000-0000-4000-8000-000000000001';
const _second = '00000000-0000-4000-8000-000000000002';
const _newStore = '00000000-0000-4000-8000-000000000003';

void main() {
  final lexicon = Future.value(
    ShoppingLexicon.fromJson(
      File('assets/locales/it/shopping.json').readAsStringSync(),
    ),
  );
  late AppDatabase db;
  late DriftSettingsBackupRepository backups;
  late DriftShoppingRepository shopping;
  Directory? scratch;

  void open(QueryExecutor executor) {
    db = AppDatabase(executor);
    backups = DriftSettingsBackupRepository(db);
    shopping = DriftShoppingRepository(db, lexicon);
  }

  setUp(() => open(NativeDatabase.memory()));
  tearDown(() async {
    await db.close();
    await scratch?.delete(recursive: true);
    scratch = null;
  });

  test(
    'round trip covers all seven settings and excludes shopping and undo',
    () async {
      final incoming = _fixtureJson();
      final logo = image.encodePng(image.Image(width: 128, height: 64));
      _stores(incoming).first['logo'] = _logoJson(logo);
      await backups.restoreBackup(_bytes(incoming));

      await shopping.add('2 latte');
      final milk = (await shopping.read()).active.single;
      expect(milk.storeId, _first);
      await shopping.setPurchased(milk.id, true);
      await shopping.add('Pizza per la festa');
      await shopping.remove((await shopping.read()).active.single.id);
      await db
          .update(db.ocrImportStates)
          .write(
            const OcrImportStatesCompanion(
              pendingBatch: Value('picker-token'),
              issues: Value('[]'),
              snapshot: Value('{"items":[]}'),
            ),
          );

      final bytes = await backups.exportBackup();
      expect(jsonDecode(utf8.decode(bytes)), incoming);
      final encoded = utf8.decode(bytes);
      expect(encoded, isNot(contains(milk.id)));
      expect(encoded, isNot(contains('Pizza per la festa')));
      expect(encoded, isNot(contains('picker-token')));
      final previous = await db.select(db.shoppingStates).getSingle();
      final ocr = await db.select(db.ocrImportStates).getSingle();
      await backups.restoreBackup(bytes);
      expect(await backups.exportBackup(), bytes);
      expect((await shopping.read()).purchased.single.id, milk.id);
      expect(
        (await db.select(db.shoppingStates).getSingle()).deletedItem,
        previous.deletedItem,
      );
      expect(await db.select(db.ocrImportStates).getSingle(), ocr);
    },
  );

  test(
    'store swaps and a removed store preserve existing rows after reopening',
    () async {
      await db.close();
      final dir = await Directory.systemTemp.createTemp('gleamlist-backup-');
      scratch = dir;
      final file = File.fromUri(dir.uri.resolve('list.sqlite'));
      open(NativeDatabase(file));
      final initial = _fixtureJson();
      const removed = '00000000-0000-4000-8000-000000000004';
      _stores(initial).add({'id': removed, 'name': 'Conad', 'logo': null});
      await backups.restoreBackup(_bytes(initial));
      for (final name in ['3 pere', '2 pane', '4 acqua', '2 latte']) {
        await shopping.add(name);
      }
      final items = {
        for (final item in (await shopping.read()).active) item.name: item.id,
      };
      await shopping.assignStore(items['pere']!, removed);
      await shopping.assignStore(items['pane']!, removed);
      await shopping.assignStore(items['acqua']!, _second);
      await shopping.setPurchased(items['pane']!, true);
      final before = await _items(db);
      await db
          .update(db.ocrImportStates)
          .write(
            OcrImportStatesCompanion(
              issues: const Value('[]'),
              snapshot: Value(
                jsonEncode({
                  'items': before.map((row) => row.toJson()).toList(),
                }),
              ),
            ),
          );

      final backup = _fixtureJson();
      _stores(backup)
        ..first['name'] = 'Lidl'
        ..last['name'] = 'Coop'
        ..insert(0, {'id': _newStore, 'name': 'Conad', 'logo': null});
      await backups.restoreBackup(_bytes(backup));
      await db.close();

      open(NativeDatabase(file));
      final after = await _items(db);
      expect(after, [
        for (final row in before)
          row.storeId == removed
              ? row.copyWith(storeId: const Value(null))
              : row,
      ]);
      final view = await shopping.read();
      expect(view.stores.map((row) => (row.id, row.name)), [
        (_newStore, 'Conad'),
        (_first, 'Lidl'),
        (_second, 'Coop'),
      ]);
      expect(view.active.first.id, items['pere']);
      expect(view.purchased.single.id, items['pane']);
      expect(view.purchased.single.storeId, isNull);
      expect(
        (await db.select(db.ocrImportStates).getSingle()).snapshot,
        isNull,
      );
    },
  );

  test(
    'invalid JSON, fields, identities, references and logo leave the database intact',
    () async {
      await backups.restoreBackup(File(_fixture).readAsBytesSync());
      await shopping.add('2 latte');
      final before = await backups.exportBackup();
      final items = await _items(db);
      final invalid = <Uint8List>[utf8.encode('{"format":')];
      for (final mutate in <void Function(Map<String, Object?>)>[
        (root) => root['schemaVersion'] = 2,
        (root) => _settings(root).remove('ocrAliases'),
        (root) => _settings(root)['shoppingItems'] = [],
        (root) => _settings(root)['autoAssignStores'] = 1,
        (root) => _settings(root)['ocrImportMode'] = 'unknown',
        (root) => (_settings(root)['departmentOrder'] as List)[0] = 'produce',
        (root) => _stores(root).last['id'] = _first,
        (root) => _stores(root).last['name'] = 'COOP',
        (root) => _association(root)['pinnedStoreId'] = _newStore,
        (root) => (_association(root)['observations'] as List).add(
          (_association(root)['observations'] as List).first,
        ),
        (root) =>
            _stores(root).first['logo'] = _logoJson(utf8.encode('not a PNG')),
        (root) => _stores(root).first['logo'] = {
          ..._logoJson(image.encodePng(image.Image(width: 1, height: 1))),
          'sha256': 'wrong',
        },
        (root) => _stores(root).first['logo'] = _logoJson(
          image.encodePng(image.Image(width: 257, height: 1)),
        ),
      ]) {
        final root = _fixtureJson();
        mutate(root);
        invalid.add(_bytes(root));
      }
      for (final bytes in invalid) {
        await expectLater(backups.restoreBackup(bytes), throwsFormatException);
        expect(await backups.exportBackup(), before);
        expect(await _items(db), items);
      }
      expect(
        () => decodeSettingsBackup(Uint8List(settingsBackupLimit + 1)),
        throwsFormatException,
      );
    },
  );

  test(
    'database failure after store removals and assignments rolls back everything',
    () async {
      await backups.restoreBackup(File(_fixture).readAsBytesSync());
      await shopping.add('2 latte');
      final id = (await shopping.read()).active.single.id;
      await shopping.setPurchased(id, true);
      await db
          .update(db.ocrImportStates)
          .write(
            const OcrImportStatesCompanion(
              issues: Value('[]'),
              snapshot: Value('{"items":[]}'),
            ),
          );
      final before = await backups.exportBackup();
      final items = await _items(db);
      final state = await db.select(db.shoppingStates).getSingle();
      final ocr = await db.select(db.ocrImportStates).getSingle();
      final replacement = _fixtureJson();
      _stores(replacement).removeAt(0);
      _settings(replacement)['storeAssociations'] = [];
      _settings(replacement)['autoAssignStores'] = false;
      await db.customStatement(
        "CREATE TRIGGER reject_test_alias BEFORE INSERT ON ocr_aliases "
        "BEGIN SELECT RAISE(ABORT, 'restore test failure'); END",
      );
      await expectLater(
        backups.restoreBackup(_bytes(replacement)),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('restore test failure'),
          ),
        ),
      );
      expect(await backups.exportBackup(), before);
      expect(await _items(db), items);
      expect(await db.select(db.shoppingStates).getSingle(), state);
      expect(await db.select(db.ocrImportStates).getSingle(), ocr);
    },
  );

  test(
    'a queued restore preserves a shopping edit committed before it',
    () async {
      await backups.restoreBackup(File(_fixture).readAsBytesSync());
      final entered = Completer<void>();
      final release = Completer<void>();
      final write = db.transaction(() async {
        await shopping.add('2 latte');
        entered.complete();
        await release.future;
      });
      await entered.future;
      final replacement = _fixtureJson();
      _stores(replacement).removeAt(0);
      _settings(replacement)['storeAssociations'] = [];
      final restore = backups.restoreBackup(_bytes(replacement));
      release.complete();
      await write;
      await restore;
      final item = (await shopping.read()).active.single;
      expect(item.name, 'latte');
      expect(item.quantityDecimal, '2');
      expect(item.storeId, isNull);
    },
  );

  test(
    'v1 fixture can supply a future field through a version-specific migration',
    () {
      final v1 = _fixtureJson();
      final v2 = {
        ...v1,
        'schemaVersion': 2,
        'settings': {..._settings(v1)},
      };
      expect(_futureSettings(v1), (automatic: true, futureFlag: false));
      expect(() => _futureSettings(v2), throwsFormatException);
      _settings(v2)['exampleFutureFlag'] = true;
      expect(_futureSettings(v2), (automatic: true, futureFlag: true));
      expect(() => decodeSettingsBackup(_bytes(v2)), throwsFormatException);
    },
  );

  test(
    'a restored vote keeps its key if the current product was renamed',
    () async {
      await backups.restoreBackup(File(_fixture).readAsBytesSync());
      await shopping.add('2 latte');
      final id = (await shopping.read()).active.single.id;
      await shopping.assignStore(id, _second);
      final oldItem = (await shopping.read()).active.single;
      final formerToken = oldItem.observationToken;
      final bytes = await backups.exportBackup();

      await shopping.edit(oldItem, (
        name: 'Latte intero',
        decimal: '2',
        unit: null,
      ), null);
      await backups.restoreBackup(bytes);
      final current = (await shopping.read()).active.single;
      await shopping.edit(current, (
        name: 'Latte fresco',
        decimal: '2',
        unit: null,
      ), null);
      await shopping.assignStore(id, _first);

      final updated = (await shopping.read()).active.single;
      expect(updated.observationToken, isNot(formerToken));
      final votes = {
        for (final vote in await db.select(db.storeObservations).get())
          vote.token: vote.productKey,
      };
      expect(votes[formerToken], 'latte');
      expect(votes[updated.observationToken], 'latte fresco');
    },
  );
}

// Exercise the migration contract without adding support for an unreleased format.
({bool automatic, bool futureFlag}) _futureSettings(Map<String, Object?> root) {
  if (root['schemaVersion'] == 1) {
    final old = decodeSettingsBackup(_bytes(root));
    return (automatic: old.autoAssignStores, futureFlag: false);
  }
  final settings = _settings(root);
  final flag = settings['exampleFutureFlag'];
  if (flag is! bool) throw const FormatException('Required in v2');
  return (automatic: settings['autoAssignStores'] as bool, futureFlag: flag);
}

Map<String, Object?> _fixtureJson() =>
    jsonDecode(File(_fixture).readAsStringSync()) as Map<String, Object?>;
Map<String, Object?> _settings(Map<String, Object?> root) =>
    root['settings'] as Map<String, Object?>;
List<Map<String, Object?>> _stores(Map<String, Object?> root) =>
    (_settings(root)['stores'] as List<Object?>).cast<Map<String, Object?>>();
Map<String, Object?> _association(Map<String, Object?> root) =>
    (_settings(root)['storeAssociations'] as List<Object?>).single
        as Map<String, Object?>;

Uint8List _bytes(Map<String, Object?> root) => utf8.encode(jsonEncode(root));

Map<String, Object?> _logoJson(Uint8List bytes) => {
  'mime': 'image/png',
  'base64': base64Encode(bytes),
  'sha256': sha256.convert(bytes).toString(),
};

Future<List<ShoppingItem>> _items(AppDatabase db) => (db.select(
  db.shoppingItems,
)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
