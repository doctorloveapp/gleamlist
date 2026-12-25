import '../../classification/shopping_lexicon.dart';
import '../../persistence/app_database.dart';

class ShoppingListProjection {
  ShoppingListProjection(
    List<ShoppingItem> items,
    this.departments,
    this.canUndo, {
    this.stores = const [],
  }) : active = items.where((item) => item.checkedOrder == null).toList(),
       purchased = items
           .where(
             (item) => item.checkedOrder != null && item.archivedAt == null,
           )
           .toList(),
       history = items.where((item) => item.archivedAt != null).toList() {
    final ranks = {
      for (final department in departments) department.id: department.position,
    };
    final storeRanks = {for (final store in stores) store.id: store.position};
    active.sort((a, b) {
      final byStore = (storeRanks[a.storeId] ?? -1).compareTo(
        storeRanks[b.storeId] ?? -1,
      );
      if (byStore != 0) return byStore;
      final byDepartment = ranks[a.departmentId]!.compareTo(
        ranks[b.departmentId]!,
      );
      if (byDepartment != 0) return byDepartment;
      final byName = _compareNames(a, b);
      return byName != 0
          ? byName
          : a.insertionOrder.compareTo(b.insertionOrder);
    });
    purchased.sort((a, b) => b.checkedOrder!.compareTo(a.checkedOrder!));
    history.sort((a, b) {
      final byName = _compareNames(a, b);
      return byName != 0 ? byName : b.checkedOrder!.compareTo(a.checkedOrder!);
    });
  }

  final List<Department> departments;
  final bool canUndo;
  final List<Store> stores;
  final List<ShoppingItem> active;
  final List<ShoppingItem> purchased;
  final List<ShoppingItem> history;

  bool startsBlock(List<ShoppingItem> items, int index) =>
      index == 0 ||
      items[index - 1].departmentId != items[index].departmentId ||
      items[index - 1].storeId != items[index].storeId;

  bool endsBlock(List<ShoppingItem> items, int index) =>
      index + 1 == items.length ||
      items[index + 1].departmentId != items[index].departmentId ||
      items[index + 1].storeId != items[index].storeId;
}

int _compareNames(ShoppingItem a, ShoppingItem b) {
  final byName = alphabeticalKey(
    a.normalizedName,
  ).compareTo(alphabeticalKey(b.normalizedName));
  return byName != 0 ? byName : a.normalizedName.compareTo(b.normalizedName);
}
