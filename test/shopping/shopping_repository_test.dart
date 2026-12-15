import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';
import 'package:gleamlist/shopping/domain/department.dart';

void main() {
  final lexicon = ShoppingLexicon.fromJson(
    File('assets/locales/it/shopping.json').readAsStringSync(),
  );

  test('recognizes Italian quantities while preserving ambiguous input', () {
    expect(lexicon.parse('2 latte'), (name: 'latte', decimal: '2', unit: null));
    expect(lexicon.parse('500 g mozzarella').unit, ShoppingUnit.g);
    expect(lexicon.parse('3 confezioni di pasta'), (
      name: 'pasta',
      decimal: '3',
      unit: ShoppingUnit.packs,
    ));
    expect(lexicon.parse('0,500 kg farina').decimal, '0.5');
    for (final input in ['Tritato 500g', '500g Tritato']) {
      expect(lexicon.parse(input), (
        name: 'Tritato',
        decimal: '500',
        unit: ShoppingUnit.g,
      ));
    }
    expect(lexicon.parse('Latte 1,5L'), (
      name: 'Latte',
      decimal: '1.5',
      unit: ShoppingUnit.l,
    ));
    for (final text in [
      '2 in 1 shampoo',
      '0 latte',
      '0,5',
      'Farina 00',
      '7 Up',
    ]) {
      expect(lexicon.parse(text).name, text);
      expect(lexicon.parse(text).decimal, isNull);
    }
  });

  test(
    'manual additions complete matching rows and preserve different quantities',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repository = DriftShoppingRepository(db, Future.value(lexicon));
      Future<ProductWrite> add(String raw) =>
          repository.addProduct(lexicon.parse(raw));
      expect(await add('LATTE'), ProductWrite.added);
      final existing = (await repository.read()).active.single;
      await repository.stores.save('Coop', null);
      final store = (await repository.stores.read()).single;
      await repository.assignStore(existing.id, store.id);
      expect(await add('Latte 1L'), ProductWrite.updated);
      expect(await add('latte'), ProductWrite.unchanged);
      final complete = (await repository.read()).active.single;
      expect(complete.id, existing.id);
      expect(complete.storeId, store.id);
      expect(complete.departmentId, existing.departmentId);
      expect((complete.quantityDecimal, complete.unitId), ('1', 'l'));
      await repository.setPurchased(existing.id, true);
      expect(await add('latte'), ProductWrite.updated);
      expect(await add('latte'), ProductWrite.unchanged);
      final reactivated = await repository.read();
      expect(reactivated.purchased, isEmpty);
      expect(reactivated.active.single, complete);
      expect(await add('Tritato 500g'), ProductWrite.added);
      expect(await add('Tritato 1kg'), ProductWrite.added);
      expect(await add('Tritato'), ProductWrite.unchanged);
      expect(await add('Latte senza lattosio'), ProductWrite.added);
      expect(await add('Latte intero'), ProductWrite.added);
      expect((await repository.read()).active, hasLength(5));
    },
  );

  test('classifies whole tokens, qualifiers and specific phrases', () {
    expect(lexicon.classify('piselli'), DepartmentId.produce);
    expect(lexicon.classify('piselli surgelati'), DepartmentId.frozen);
    expect(lexicon.classify('pollo arrosto'), DepartmentId.deli);
    expect(lexicon.classify('brillantante'), DepartmentId.household);
    expect(lexicon.classify('salerno'), DepartmentId.other);
    expect(lexicon.classify('pollo e salmone'), DepartmentId.other);
    expect(productKey(' CAFFE\u0300  '), 'caffè');
  });

  test(
    'CRUD, exact undo, check, ordering and corrections survive database reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'gleamlist-phase-two-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('list.sqlite'));
      var db = AppDatabase(NativeDatabase(file));
      addTearDown(() => db.close());
      var repository = DriftShoppingRepository(db, Future.value(lexicon));

      await repository.add('500 g salmone fresco');
      await repository.add('banana');
      await repository.add('pizza surgelata');
      await repository.add('Àglio');
      var list = await repository.read();
      expect(list.active.map((row) => row.name), [
        'Àglio',
        'banana',
        'salmone fresco',
        'pizza surgelata',
      ]);
      final fish = list.active[2];
      await repository.setPurchased(fish.id, true);
      expect((await repository.read()).purchased.single.id, fish.id);
      await repository.moveDepartment(DepartmentId.frozen, 5);
      await repository.moveDepartment(DepartmentId.other, 0);
      await repository.edit(fish, (
        name: fish.name,
        decimal: '2',
        unit: ShoppingUnit.pieces,
      ), DepartmentId.fish);
      final checked = (await repository.read()).purchased.single;
      await repository.remove(fish.id);

      await db.close();
      db = AppDatabase(NativeDatabase(file));
      repository = DriftShoppingRepository(db, Future.value(lexicon));
      list = await repository.read();
      expect(list.canUndo, isTrue);
      expect(list.purchased, isEmpty);
      expect(list.departments[5].id, DepartmentId.frozen);
      expect(list.departments.last.id, DepartmentId.other);
      await repository.undoRemoval();
      expect((await repository.read()).purchased.single, checked);
      await repository.setPurchased(fish.id, false);
      expect((await repository.read()).active.map((row) => row.name), [
        'Àglio',
        'banana',
        'pizza surgelata',
        'salmone fresco',
      ]);
      await repository.edit(fish, (
        name: 'salmone fresco',
        decimal: '2',
        unit: ShoppingUnit.pieces,
      ), DepartmentId.deli);
      await repository.add('salmone fresco');
      final pair = (await repository.read()).active.where(
        (row) => row.name == 'salmone fresco',
      );
      expect(
        pair.every((row) => row.departmentId == DepartmentId.deli),
        isTrue,
      );
      expect(pair.first.id, fish.id);
    },
  );
}
