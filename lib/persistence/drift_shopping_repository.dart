import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../classification/shopping_lexicon.dart';
import '../shopping/domain/shopping_list_projection.dart';
import 'app_database.dart';
import 'drift_store_repository.dart';
import 'tables/shopping_tables.dart';

enum ProductWrite { added, updated, unchanged }

class DriftShoppingRepository {
  DriftShoppingRepository(this._db, this._lexicon)
    : stores = DriftStoreRepository(_db);

  final AppDatabase _db;
  final Future<ShoppingLexicon> _lexicon;
  static const locale = 'it';
  final DriftStoreRepository stores;

  Future<ShoppingListProjection> read() => _db.transaction(() async {
    final items = await _db.select(_db.shoppingItems).get();
    final departments = await _departments();
    return ShoppingListProjection(
      items,
      departments,
      (await _state()).deletedItem != null,
      stores: await stores.read(),
    );
  });

  Stream<ShoppingListProjection> watch() => _db
      .customSelect(
        'SELECT id FROM shopping_states',
        readsFrom: {
          _db.shoppingStates,
          _db.shoppingItems,
          _db.departments,
          _db.stores,
        },
      )
      .watch()
      .asyncMap((_) => read());

  Future<void> add(String raw) async {
    await addProduct(await parse(raw));
  }

  Future<ProductInput> parse(String raw) async => (await _lexicon).parse(raw);

  Future<ProductWrite> addProduct(ProductInput input) =>
      _db.transaction(() async {
        final result = await reconcileActiveProduct(input);
        if (result != ProductWrite.unchanged) await _db.clearImportUndo();
        return result;
      });

  // Both entry points call this inside their transaction.
  Future<ProductWrite> reconcileActiveProduct(
    ProductInput input, {
    String? ocrSourceKey,
  }) async {
    final key = productKey(input.name);
    if (key.isEmpty) return ProductWrite.unchanged;
    final current =
        await (_db.select(_db.shoppingItems)
              ..where(
                (row) =>
                    row.normalizedName.equals(key) & row.checkedOrder.isNull(),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.insertionOrder)]))
            .get();
    if (input.decimal == null && input.unit == null && current.isNotEmpty) {
      return ProductWrite.unchanged;
    }
    final unit = input.unit?.name;
    final compatible = current
        .where(
          (row) =>
              (input.decimal == null ||
                  row.quantityDecimal == input.decimal ||
                  (row.quantityDecimal == null && row.quantityText == null)) &&
              (unit == null || row.unitId == null || row.unitId == unit),
        )
        .toList();
    if (compatible.any(
      (row) =>
          (input.decimal == null || row.quantityDecimal == input.decimal) &&
          (unit == null || row.unitId == unit),
    )) {
      return ProductWrite.unchanged;
    }
    if (compatible.isNotEmpty) {
      final shapes = compatible
          .map((row) => (row.quantityDecimal, row.unitId, row.quantityText))
          .toSet();
      if (shapes.length > 1) return ProductWrite.unchanged;
      final row = compatible.first;
      await (_db.update(
        _db.shoppingItems,
      )..where((item) => item.id.equals(row.id))).write(
        ShoppingItemsCompanion(
          quantityDecimal: Value(row.quantityDecimal ?? input.decimal),
          unitId: Value(row.unitId ?? unit),
        ),
      );
      return ProductWrite.updated;
    }
    await insertNewItem(input, ocrSourceKey: ocrSourceKey);
    return ProductWrite.added;
  }

  // Called within the transaction of a manual add or a completed import.
  Future<void> insertNewItem(ProductInput input, {String? ocrSourceKey}) async {
    final key = productKey(input.name);
    await _db
        .into(_db.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            id: const Uuid().v4(),
            name: input.name,
            normalizedName: key,
            locale: locale,
            quantityDecimal: Value(input.decimal),
            unitId: Value(input.unit?.name),
            departmentId: await _classify(key, await _lexicon),
            storeId: Value(await stores.learning.automaticStore(locale, key)),
            insertionOrder: await _db.nextShoppingSequence(),
            source: Value(
              ocrSourceKey == null
                  ? ShoppingItemSource.manual
                  : ShoppingItemSource.ocr,
            ),
            ocrSourceKey: Value(ocrSourceKey),
          ),
        );
  }

  Future<void> edit(
    ShoppingItem item,
    ProductInput input,
    DepartmentId? department, {
    bool rememberOcr = false,
    ({String? storeId})? assignment,
  }) async {
    final key = productKey(input.name);
    if (key.isEmpty) throw ArgumentError.value(input.name, 'name');
    final lexicon = await _lexicon;
    await _db.transaction(() async {
      final current = await (_db.select(
        _db.shoppingItems,
      )..where((row) => row.id.equals(item.id))).getSingleOrNull();
      if (current == null) return;
      final sourceKey = current.ocrSourceKey;
      if (rememberOcr &&
          sourceKey != null &&
          sourceKey.isNotEmpty &&
          sourceKey != key) {
        await _db
            .into(_db.ocrAliases)
            .insertOnConflictUpdate(
              OcrAliasesCompanion.insert(
                locale: current.locale,
                sourceKey: sourceKey,
                correctedName: input.name.trim(),
              ),
            );
      }
      await stores.learning.transfer(current, key);
      if (department != null) {
        await _db
            .into(_db.departmentOverrides)
            .insertOnConflictUpdate(
              DepartmentOverridesCompanion.insert(
                locale: locale,
                productKey: key,
                departmentId: department,
              ),
            );
      }
      final resolved =
          department ??
          (key == current.normalizedName
              ? current.departmentId
              : await _classify(key, lexicon));
      final name = input.name.trim();
      final productChanged =
          current.name != name ||
          current.quantityDecimal != input.decimal ||
          current.unitId != input.unit?.name ||
          current.departmentId != resolved;
      final assignmentChanged =
          assignment != null && assignment.storeId != current.storeId;
      if (productChanged) {
        await (_db.update(
          _db.shoppingItems,
        )..where((row) => row.id.equals(item.id))).write(
          ShoppingItemsCompanion(
            name: Value(name),
            normalizedName: Value(key),
            quantityDecimal: Value(input.decimal),
            unitId: Value(input.unit?.name),
            departmentId: Value(resolved),
          ),
        );
      }
      if (assignmentChanged) {
        await _writeStore(
          current.copyWith(normalizedName: key),
          assignment.storeId,
        );
      }
      if (productChanged || assignmentChanged) await _db.clearImportUndo();
    });
  }

  Future<void> assignStore(String id, String? storeId) =>
      _db.transaction(() async {
        final item = await (_db.select(
          _db.shoppingItems,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (item == null || item.storeId == storeId) return;
        await _writeStore(item, storeId);
        await _db.clearImportUndo();
      });

  Future<void> _writeStore(ShoppingItem item, String? storeId) async {
    final token = await stores.learning.record(item, storeId);
    await (_db.update(
      _db.shoppingItems,
    )..where((row) => row.id.equals(item.id))).write(
      ShoppingItemsCompanion(
        storeId: Value(storeId),
        observationToken: Value(token),
      ),
    );
  }

  Future<void> setPurchased(String id, bool checked) =>
      _db.transaction(() async {
        final item = await (_db.select(
          _db.shoppingItems,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (item == null || (item.checkedOrder != null) == checked) return;
        await (_db.update(
          _db.shoppingItems,
        )..where((row) => row.id.equals(id))).write(
          ShoppingItemsCompanion(
            checkedOrder: Value(
              checked ? await _db.nextShoppingSequence() : null,
            ),
          ),
        );
        await _db.clearImportUndo();
      });

  Future<void> remove(String id) => _db.transaction(() async {
    final items = await (_db.delete(
      _db.shoppingItems,
    )..where((row) => row.id.equals(id))).goAndReturn();
    if (items.isEmpty) return;
    await _db.clearImportUndo();
    await _db
        .update(_db.shoppingStates)
        .write(
          ShoppingStatesCompanion(
            deletedItem: Value(jsonEncode(items.single.toJson())),
          ),
        );
  });

  Future<void> undoRemoval() => _db.transaction(() async {
    final saved = (await _state()).deletedItem;
    if (saved == null) return;
    final item = ShoppingItem.fromJson(
      jsonDecode(saved) as Map<String, Object?>,
    );
    final store = item.storeId;
    final available =
        store == null ||
        await (_db.select(
              _db.stores,
            )..where((row) => row.id.equals(store))).getSingleOrNull() !=
            null;
    await _db
        .into(_db.shoppingItems)
        .insert(available ? item : item.copyWith(storeId: const Value(null)));
    await _db
        .update(_db.shoppingStates)
        .write(const ShoppingStatesCompanion(deletedItem: Value(null)));
    await _db.clearImportUndo();
  });

  Future<void> moveDepartment(
    DepartmentId id,
    int position,
  ) => _db.transaction(() async {
    final order = await _departments();
    final old = order.indexWhere((row) => row.id == id);
    if (id == DepartmentId.other ||
        old < 0 ||
        position < 0 ||
        position >= order.length - 1 ||
        old == position) {
      return;
    }
    order.insert(position, order.removeAt(old));
    // Temporary distinct positions avoid collisions with the UNIQUE constraint.
    await _db.customUpdate(
      'UPDATE departments SET position = -position - 1',
      updates: {_db.departments},
      updateKind: UpdateKind.update,
    );
    await _db.batch((batch) {
      for (final (index, row) in order.indexed) {
        batch.update(
          _db.departments,
          DepartmentsCompanion(position: Value(index)),
          where: (department) => department.id.equals(row.id.name),
        );
      }
    });
  });

  Future<DepartmentId> _classify(String key, ShoppingLexicon lexicon) async {
    final override =
        await (_db.select(_db.departmentOverrides)..where(
              (row) => row.locale.equals(locale) & row.productKey.equals(key),
            ))
            .getSingleOrNull();
    return override?.departmentId ?? lexicon.classify(key);
  }

  Future<List<Department>> _departments() => (_db.select(
    _db.departments,
  )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();

  Future<ShoppingState> _state() => _db.select(_db.shoppingStates).getSingle();
}
