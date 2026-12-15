import 'package:drift/drift.dart';

import '../../shopping/domain/department.dart';

export '../../shopping/domain/department.dart';

enum ShoppingItemSource { manual, ocr }

class OcrImportStates extends Table {
  IntColumn get id => integer()();
  TextColumn get pendingBatch => text().nullable()();
  TextColumn get issues => text().nullable()();
  TextColumn get snapshot => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

class ShoppingStates extends Table {
  IntColumn get id => integer()();
  IntColumn get sequence => integer()();
  TextColumn get deletedItem => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

class Departments extends Table {
  TextColumn get id => textEnum<DepartmentId>()();
  IntColumn get position => integer().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text().unique()();
  BlobColumn get logo => blob().nullable()();
  IntColumn get position => integer().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(name: 'shopping_items_store', columns: {#storeId})
class ShoppingItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get locale => text()();
  TextColumn get quantityDecimal => text().nullable()();
  TextColumn get unitId => text().nullable()();
  TextColumn get quantityText => text().nullable()();
  TextColumn get departmentId =>
      textEnum<DepartmentId>().references(Departments, #id)();
  TextColumn get storeId =>
      text().nullable().references(Stores, #id, onDelete: KeyAction.setNull)();
  IntColumn get insertionOrder => integer().unique()();
  IntColumn get checkedOrder => integer().nullable().unique()();
  DateTimeColumn get purchasedAt => dateTime().nullable()();
  DateTimeColumn get legacyPurchaseTrackedFrom => dateTime().nullable()();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  TextColumn get source =>
      textEnum<ShoppingItemSource>().withDefault(const Constant('manual'))();
  TextColumn get ocrSourceKey => text().nullable()();
  TextColumn get observationToken => text().nullable().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
