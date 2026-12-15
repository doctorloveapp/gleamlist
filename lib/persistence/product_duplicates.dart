import 'package:drift/drift.dart';

import 'app_database.dart';

typedef ProductAmount = ({String? decimal, String? unit, String? legacy});

ProductAmount amountOf(ShoppingItem item) => (
  decimal: item.quantityDecimal,
  unit: item.unitId,
  legacy: item.quantityText,
);

bool compatibleAmounts(ProductAmount a, ProductAmount b) =>
    (a.unit == null || b.unit == null || a.unit == b.unit) &&
    (a.decimal == null || b.decimal == null || a.decimal == b.decimal) &&
    (a.legacy == null || b.legacy == null || a.legacy == b.legacy) &&
    (a.decimal == null || b.legacy == null) &&
    (b.decimal == null || a.legacy == null);

ProductAmount completeAmount(ProductAmount a, ProductAmount b) => (
  decimal: a.decimal ?? b.decimal,
  unit: a.unit ?? b.unit,
  legacy: a.legacy ?? b.legacy,
);

bool ambiguousAmounts(List<ShoppingItem> rows) {
  ProductAmount amount = (decimal: null, unit: null, legacy: null);
  for (final row in rows) {
    final next = amountOf(row);
    if (!compatibleAmounts(amount, next)) return true;
    amount = completeAmount(amount, next);
  }
  return false;
}

class ProductDuplicates {
  ProductDuplicates(this._db);

  final AppDatabase _db;

  Future<List<ShoppingItem>> matches(String locale, String key) async {
    final rows =
        await (_db.select(_db.shoppingItems)..where(
              (row) =>
                  row.locale.equals(locale) & row.normalizedName.equals(key),
            ))
            .get();
    return rows..sort(_byPriority);
  }

  Future<void> repairAll() async {
    final groups = <(String, String), List<ShoppingItem>>{};
    for (final item in await _db.select(_db.shoppingItems).get()) {
      (groups[(item.locale, item.normalizedName)] ??= []).add(item);
    }
    for (final group in groups.values.where((group) => group.length > 1)) {
      await repair(group);
    }
  }

  Future<void> repair(List<ShoppingItem> rows) async {
    final pending = [...rows]..sort(_byPriority);
    while (pending.isNotEmpty) {
      final winner = pending.removeAt(0);
      var amount = amountOf(winner);
      final duplicates = <ShoppingItem>[];
      for (final row in pending) {
        final next = amountOf(row);
        if (!compatibleAmounts(amount, next)) continue;
        duplicates.add(row);
        amount = completeAmount(amount, next);
      }
      if (duplicates.isEmpty) continue;
      pending.removeWhere(duplicates.contains);
      final values = await consolidate(winner, duplicates, amount);
      await (_db.update(
        _db.shoppingItems,
      )..where((row) => row.id.equals(winner.id))).write(values);
    }
  }

  Future<ShoppingItemsCompanion> consolidate(
    ShoppingItem winner,
    Iterable<ShoppingItem> duplicates,
    ProductAmount amount,
  ) async {
    amount = completeAmount(amountOf(winner), amount);
    var store = winner.storeId;
    var ocrKey = winner.ocrSourceKey;
    var token = winner.observationToken;
    for (final row in duplicates) {
      amount = completeAmount(amount, amountOf(row));
      // An observation also records the user's explicit choice to clear a store.
      if (store == null && token == null) {
        store = row.storeId;
        token = row.observationToken;
      }
      ocrKey ??= row.ocrSourceKey;
    }
    if (duplicates.isNotEmpty) {
      await (_db.delete(
        _db.shoppingItems,
      )..where((row) => row.id.isIn(duplicates.map((item) => item.id)))).go();
    }
    return ShoppingItemsCompanion(
      quantityDecimal: Value(amount.decimal),
      unitId: Value(amount.unit),
      quantityText: Value(amount.legacy),
      storeId: Value(store),
      observationToken: Value(token),
      ocrSourceKey: Value(ocrKey),
    );
  }

  static int _byPriority(ShoppingItem a, ShoppingItem b) {
    final aChecked = a.checkedOrder;
    final bChecked = b.checkedOrder;
    if (aChecked == null && bChecked == null) {
      return a.insertionOrder.compareTo(b.insertionOrder);
    }
    if (aChecked == null) return -1;
    if (bChecked == null) return 1;
    return bChecked.compareTo(aChecked);
  }
}
