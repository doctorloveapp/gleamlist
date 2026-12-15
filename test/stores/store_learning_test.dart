import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/shopping/domain/store_learning.dart';

void main() {
  final lexicon = ShoppingLexicon.fromJson(
    File('assets/locales/it/shopping.json').readAsStringSync(),
  );
  test(
    'threshold applies to at most five observations and includes unassignments',
    () {
      expect(learnedStore(['a', 'a']), isNull);
      expect(learnedStore(['a', 'a', 'a']), 'a');
      expect(learnedStore(['a', 'a', 'a', null]), isNull);
      expect(learnedStore(['a', 'a', 'a', 'a', 'b', 'b']), 'a');
      expect(learnedStore(['a', 'b', 'a', 'b', 'a']), isNull);
      expect(learnedStore([], pinnedStoreId: 'b'), 'b');
    },
  );

  test(
    'manual votes are distinct; automatic assignments and check changes do not vote',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = DriftShoppingRepository(db, Future.value(lexicon));
      final stores = repository.stores;
      await stores.save('Lidl', null);
      await stores.save('Coop', null);
      final [lidl, coop] = await stores.read();
      final learning = stores.learning;

      Future<ShoppingItem> add() async {
        await repository.add('latte');
        return (await repository.read()).active.reduce(
          (a, b) => a.insertionOrder > b.insertionOrder ? a : b,
        );
      }

      final first = await add();
      await repository.assignStore(first.id, lidl.id);
      await repository.assignStore(first.id, coop.id);
      await repository.assignStore(first.id, lidl.id);
      await repository.assignStore(first.id, lidl.id);
      expect((await learning.watch().first).single.votes, 1);
      await repository.assignStore((await add()).id, lidl.id);
      await repository.assignStore((await add()).id, lidl.id);
      expect((await learning.watch().first).single.suggested, lidl.id);
      final unassigned = await add();
      expect(unassigned.storeId, isNull);
      await learning.setAutomatic(true);
      expect((await repository.read()).active.first.id, unassigned.id);
      final automatic = await add();
      expect(automatic.storeId, lidl.id);
      await repository.setPurchased(automatic.id, true);
      await repository.setPurchased(automatic.id, false);
      expect((await learning.watch().first).single.votes, 3);
      await repository.assignStore(automatic.id, null);
      expect((await learning.watch().first).single.suggested, isNull);
      await learning.pin('it', 'latte', coop.id);
      final pinned = await add();
      expect(pinned.storeId, coop.id);
      await repository.assignStore(pinned.id, lidl.id);
      expect((await learning.watch().first).single.pinned, isNull);
      await repository.edit(pinned, (
        name: 'latte intero',
        decimal: null,
        unit: null,
      ), null);
      final renamed = (await learning.watch().first).singleWhere(
        (row) => row.key == 'latte intero',
      );
      expect(renamed.votes, 1);
      await learning.reset(locale: 'it', key: 'latte intero');
      expect((await learning.watch().first).map((row) => row.key), ['latte']);
      await learning.reset();
      expect(await learning.watch().first, isEmpty);
      expect(await db.select(db.storeObservations).get(), isEmpty);
    },
  );
}
