import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/persistence/drift_store_repository.dart';
import 'package:gleamlist/settings/presentation/store_logo.dart';
import 'package:gleamlist/shopping/domain/department.dart';
import 'package:image/image.dart' as img;

void main() {
  final lexicon = ShoppingLexicon.fromJson(
    File('assets/locales/it/shopping.json').readAsStringSync(),
  );
  test('logo limits preserve proportions and reject malformed images', () {
    final original = img.Image(width: 720, height: 360);
    final rng = math.Random(1);
    for (final pixel in original) {
      pixel.setRgb(rng.nextInt(256), rng.nextInt(256), rng.nextInt(256));
    }
    final encoded = normalizeStoreLogo(img.encodePng(original));
    final decoded = img.decodePng(encoded)!;
    expect(encoded.length, lessThanOrEqualTo(128 * 1024));
    expect(decoded.width, lessThanOrEqualTo(256));
    expect(decoded.width, decoded.height * 2);
    expect(
      () => normalizeStoreLogo(
        img.encodePng(img.Image(width: 1, height: 1)).sublist(0, 3),
      ),
      throwsFormatException,
    );
  });

  test(
    'store changes preserve checked rows, order and logos on reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gleamlist-phase-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('list.sqlite'));
      var db = AppDatabase(NativeDatabase(file));
      addTearDown(() => db.close());
      var repository = DriftShoppingRepository(db, Future.value(lexicon));
      final logo = img.encodePng(img.Image(width: 10, height: 5));
      await repository.stores.save('Lidl', logo);
      await repository.stores.save('Coop', null);
      final [lidl, coop] = await repository.stores.read();
      await expectLater(
        repository.stores.save(' LIDL ', null),
        throwsA(isA<DuplicateStoreName>()),
      );
      await repository.stores.save('Lidl Centro', logo, id: lidl.id);
      await repository.stores.move(coop.id, 0);
      await repository.add('2 latte');
      await repository.add('500 g salmone fresco');
      await repository.add('banana');
      await repository.add('pizza surgelata');
      final items = {
        for (final item in (await repository.read()).active) item.name: item.id,
      };
      await repository.assignStore(items['latte']!, lidl.id);
      await repository.assignStore(items['salmone fresco']!, coop.id);
      await repository.assignStore(items['pizza surgelata']!, coop.id);
      await repository.moveDepartment(DepartmentId.frozen, 5);
      expect((await repository.read()).active.map((row) => row.name), [
        'banana',
        'pizza surgelata',
        'salmone fresco',
        'latte',
      ]);
      final fish = items['salmone fresco']!;
      await repository.setPurchased(fish, true);
      await repository.stores.learning.pin('it', 'salmone fresco', coop.id);
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      repository = DriftShoppingRepository(db, Future.value(lexicon));
      expect((await repository.stores.read()).map((store) => store.id), [
        coop.id,
        lidl.id,
      ]);
      expect((await repository.stores.read()).last.logo, logo);
      expect((await repository.read()).purchased.single.storeId, coop.id);
      await repository.setPurchased(fish, false);
      expect((await repository.read()).active[2].id, fish);
      await repository.setPurchased(fish, true);
      await repository.stores.remove(coop.id);
      final list = await repository.read();
      expect(list.purchased.single.storeId, isNull);
      expect(list.purchased.single.checkedOrder, isNotNull);
      expect(list.purchased.single.quantityDecimal, '500');
      expect(list.active.map((row) => row.storeId), [null, null, lidl.id]);
      final learned = (await repository.stores.learning.watch().first)
          .singleWhere((row) => row.key == 'salmone fresco');
      expect(learned.pinned, isNull);
      expect(learned.votes, 1);
      expect(learned.suggested, isNull);
    },
  );

  test(
    'undo of a deleted product survives deletion of its assigned store',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = DriftShoppingRepository(db, Future.value(lexicon));
      await repository.stores.save('Coop', null);
      final store = (await repository.stores.read()).single;
      await repository.add('2 uova');
      final item = (await repository.read()).active.single;
      await repository.assignStore(item.id, store.id);
      await repository.remove(item.id);
      await repository.stores.remove(store.id);
      await repository.undoRemoval();
      final restored = (await repository.read()).active.single;
      expect(restored.id, item.id);
      expect(restored.quantityDecimal, '2');
      expect(restored.storeId, isNull);
    },
  );
}
