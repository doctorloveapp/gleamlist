import 'package:drift/drift.dart';

import '../../settings/domain/shopping_preferences.dart';
import 'shopping_tables.dart';

class Preferences extends Table {
  IntColumn get id => integer()();
  TextColumn get ocrImportMode => textEnum<OcrImportMode>()();
  BoolColumn get autoAssignStores => boolean()();
  BoolColumn get checkUpdatesOnStartup =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

class StoreAssociations extends Table {
  TextColumn get locale => text()();
  TextColumn get productKey => text()();
  TextColumn get pinnedStoreId =>
      text().nullable().references(Stores, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column<Object>> get primaryKey => {locale, productKey};
}

class StoreObservations extends Table {
  TextColumn get token => text()();
  TextColumn get locale => text()();
  TextColumn get productKey => text()();
  TextColumn get storeId =>
      text().nullable().references(Stores, #id, onDelete: KeyAction.setNull)();
  IntColumn get observationOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {token};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (locale, product_key) REFERENCES '
        'store_associations (locale, product_key) ON DELETE CASCADE',
  ];
}

class DepartmentOverrides extends Table {
  TextColumn get locale => text()();
  TextColumn get productKey => text()();
  TextColumn get departmentId =>
      textEnum<DepartmentId>().references(Departments, #id)();

  @override
  Set<Column<Object>> get primaryKey => {locale, productKey};
}

@DataClassName('OcrAlias')
class OcrAliases extends Table {
  TextColumn get locale => text()();
  TextColumn get sourceKey => text()();
  TextColumn get correctedName => text()();

  @override
  Set<Column<Object>> get primaryKey => {locale, sourceKey};
}
