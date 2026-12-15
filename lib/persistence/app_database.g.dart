// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DepartmentsTable extends Departments
    with TableInfo<$DepartmentsTable, Department> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepartmentsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DepartmentId, String> id =
      GeneratedColumn<String>(
        'id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DepartmentId>($DepartmentsTable.$converterid);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'departments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Department> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Department map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Department(
      id: $DepartmentsTable.$converterid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}id'],
        )!,
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $DepartmentsTable createAlias(String alias) {
    return $DepartmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DepartmentId, String, String> $converterid =
      const EnumNameConverter<DepartmentId>(DepartmentId.values);
}

class Department extends DataClass implements Insertable<Department> {
  final DepartmentId id;
  final int position;
  const Department({required this.id, required this.position});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['id'] = Variable<String>($DepartmentsTable.$converterid.toSql(id));
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  DepartmentsCompanion toCompanion(bool nullToAbsent) {
    return DepartmentsCompanion(id: Value(id), position: Value(position));
  }

  factory Department.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Department(
      id: $DepartmentsTable.$converterid.fromJson(
        serializer.fromJson<String>(json['id']),
      ),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(
        $DepartmentsTable.$converterid.toJson(id),
      ),
      'position': serializer.toJson<int>(position),
    };
  }

  Department copyWith({DepartmentId? id, int? position}) =>
      Department(id: id ?? this.id, position: position ?? this.position);
  Department copyWithCompanion(DepartmentsCompanion data) {
    return Department(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Department(')
          ..write('id: $id, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Department &&
          other.id == this.id &&
          other.position == this.position);
}

class DepartmentsCompanion extends UpdateCompanion<Department> {
  final Value<DepartmentId> id;
  final Value<int> position;
  final Value<int> rowid;
  const DepartmentsCompanion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepartmentsCompanion.insert({
    required DepartmentId id,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position);
  static Insertable<Department> custom({
    Expression<String>? id,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepartmentsCompanion copyWith({
    Value<DepartmentId>? id,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return DepartmentsCompanion(
      id: id ?? this.id,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(
        $DepartmentsTable.$converterid.toSql(id.value),
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepartmentsCompanion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoresTable extends Stores with TableInfo<$StoresTable, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<Uint8List> logo = GeneratedColumn<Uint8List>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    logo,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}logo'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class Store extends DataClass implements Insertable<Store> {
  final String id;
  final String name;
  final String normalizedName;
  final Uint8List? logo;
  final int position;
  const Store({
    required this.id,
    required this.name,
    required this.normalizedName,
    this.logo,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<Uint8List>(logo);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      position: Value(position),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      logo: serializer.fromJson<Uint8List?>(json['logo']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'logo': serializer.toJson<Uint8List?>(logo),
      'position': serializer.toJson<int>(position),
    };
  }

  Store copyWith({
    String? id,
    String? name,
    String? normalizedName,
    Value<Uint8List?> logo = const Value.absent(),
    int? position,
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    logo: logo.present ? logo.value : this.logo,
    position: position ?? this.position,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      logo: data.logo.present ? data.logo.value : this.logo,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('logo: $logo, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    normalizedName,
    $driftBlobEquality.hash(logo),
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          $driftBlobEquality.equals(other.logo, this.logo) &&
          other.position == this.position);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<Uint8List?> logo;
  final Value<int> position;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.logo = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String name,
    required String normalizedName,
    this.logo = const Value.absent(),
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       normalizedName = Value(normalizedName),
       position = Value(position);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<Uint8List>? logo,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (logo != null) 'logo': logo,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<Uint8List?>? logo,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      logo: logo ?? this.logo,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (logo.present) {
      map['logo'] = Variable<Uint8List>(logo.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('logo: $logo, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingItemsTable extends ShoppingItems
    with TableInfo<$ShoppingItemsTable, ShoppingItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityDecimalMeta = const VerificationMeta(
    'quantityDecimal',
  );
  @override
  late final GeneratedColumn<String> quantityDecimal = GeneratedColumn<String>(
    'quantity_decimal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityTextMeta = const VerificationMeta(
    'quantityText',
  );
  @override
  late final GeneratedColumn<String> quantityText = GeneratedColumn<String>(
    'quantity_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DepartmentId, String>
  departmentId = GeneratedColumn<String>(
    'department_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES departments (id)',
    ),
  ).withConverter<DepartmentId>($ShoppingItemsTable.$converterdepartmentId);
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _insertionOrderMeta = const VerificationMeta(
    'insertionOrder',
  );
  @override
  late final GeneratedColumn<int> insertionOrder = GeneratedColumn<int>(
    'insertion_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _checkedOrderMeta = const VerificationMeta(
    'checkedOrder',
  );
  @override
  late final GeneratedColumn<int> checkedOrder = GeneratedColumn<int>(
    'checked_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legacyPurchaseTrackedFromMeta =
      const VerificationMeta('legacyPurchaseTrackedFrom');
  @override
  late final GeneratedColumn<DateTime> legacyPurchaseTrackedFrom =
      GeneratedColumn<DateTime>(
        'legacy_purchase_tracked_from',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ShoppingItemSource, String>
  source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  ).withConverter<ShoppingItemSource>($ShoppingItemsTable.$convertersource);
  static const VerificationMeta _ocrSourceKeyMeta = const VerificationMeta(
    'ocrSourceKey',
  );
  @override
  late final GeneratedColumn<String> ocrSourceKey = GeneratedColumn<String>(
    'ocr_source_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observationTokenMeta = const VerificationMeta(
    'observationToken',
  );
  @override
  late final GeneratedColumn<String> observationToken = GeneratedColumn<String>(
    'observation_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    locale,
    quantityDecimal,
    unitId,
    quantityText,
    departmentId,
    storeId,
    insertionOrder,
    checkedOrder,
    purchasedAt,
    legacyPurchaseTrackedFrom,
    archivedAt,
    source,
    ocrSourceKey,
    observationToken,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('quantity_decimal')) {
      context.handle(
        _quantityDecimalMeta,
        quantityDecimal.isAcceptableOrUnknown(
          data['quantity_decimal']!,
          _quantityDecimalMeta,
        ),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('quantity_text')) {
      context.handle(
        _quantityTextMeta,
        quantityText.isAcceptableOrUnknown(
          data['quantity_text']!,
          _quantityTextMeta,
        ),
      );
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('insertion_order')) {
      context.handle(
        _insertionOrderMeta,
        insertionOrder.isAcceptableOrUnknown(
          data['insertion_order']!,
          _insertionOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_insertionOrderMeta);
    }
    if (data.containsKey('checked_order')) {
      context.handle(
        _checkedOrderMeta,
        checkedOrder.isAcceptableOrUnknown(
          data['checked_order']!,
          _checkedOrderMeta,
        ),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    }
    if (data.containsKey('legacy_purchase_tracked_from')) {
      context.handle(
        _legacyPurchaseTrackedFromMeta,
        legacyPurchaseTrackedFrom.isAcceptableOrUnknown(
          data['legacy_purchase_tracked_from']!,
          _legacyPurchaseTrackedFromMeta,
        ),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('ocr_source_key')) {
      context.handle(
        _ocrSourceKeyMeta,
        ocrSourceKey.isAcceptableOrUnknown(
          data['ocr_source_key']!,
          _ocrSourceKeyMeta,
        ),
      );
    }
    if (data.containsKey('observation_token')) {
      context.handle(
        _observationTokenMeta,
        observationToken.isAcceptableOrUnknown(
          data['observation_token']!,
          _observationTokenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      quantityDecimal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_decimal'],
      ),
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      quantityText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_text'],
      ),
      departmentId: $ShoppingItemsTable.$converterdepartmentId.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}department_id'],
        )!,
      ),
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      ),
      insertionOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insertion_order'],
      )!,
      checkedOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_order'],
      ),
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      ),
      legacyPurchaseTrackedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}legacy_purchase_tracked_from'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      source: $ShoppingItemsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      ocrSourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_source_key'],
      ),
      observationToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observation_token'],
      ),
    );
  }

  @override
  $ShoppingItemsTable createAlias(String alias) {
    return $ShoppingItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DepartmentId, String, String>
  $converterdepartmentId = const EnumNameConverter<DepartmentId>(
    DepartmentId.values,
  );
  static JsonTypeConverter2<ShoppingItemSource, String, String>
  $convertersource = const EnumNameConverter<ShoppingItemSource>(
    ShoppingItemSource.values,
  );
}

class ShoppingItem extends DataClass implements Insertable<ShoppingItem> {
  final String id;
  final String name;
  final String normalizedName;
  final String locale;
  final String? quantityDecimal;
  final String? unitId;
  final String? quantityText;
  final DepartmentId departmentId;
  final String? storeId;
  final int insertionOrder;
  final int? checkedOrder;
  final DateTime? purchasedAt;
  final DateTime? legacyPurchaseTrackedFrom;
  final DateTime? archivedAt;
  final ShoppingItemSource source;
  final String? ocrSourceKey;
  final String? observationToken;
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.locale,
    this.quantityDecimal,
    this.unitId,
    this.quantityText,
    required this.departmentId,
    this.storeId,
    required this.insertionOrder,
    this.checkedOrder,
    this.purchasedAt,
    this.legacyPurchaseTrackedFrom,
    this.archivedAt,
    required this.source,
    this.ocrSourceKey,
    this.observationToken,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['locale'] = Variable<String>(locale);
    if (!nullToAbsent || quantityDecimal != null) {
      map['quantity_decimal'] = Variable<String>(quantityDecimal);
    }
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || quantityText != null) {
      map['quantity_text'] = Variable<String>(quantityText);
    }
    {
      map['department_id'] = Variable<String>(
        $ShoppingItemsTable.$converterdepartmentId.toSql(departmentId),
      );
    }
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<String>(storeId);
    }
    map['insertion_order'] = Variable<int>(insertionOrder);
    if (!nullToAbsent || checkedOrder != null) {
      map['checked_order'] = Variable<int>(checkedOrder);
    }
    if (!nullToAbsent || purchasedAt != null) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt);
    }
    if (!nullToAbsent || legacyPurchaseTrackedFrom != null) {
      map['legacy_purchase_tracked_from'] = Variable<DateTime>(
        legacyPurchaseTrackedFrom,
      );
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    {
      map['source'] = Variable<String>(
        $ShoppingItemsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || ocrSourceKey != null) {
      map['ocr_source_key'] = Variable<String>(ocrSourceKey);
    }
    if (!nullToAbsent || observationToken != null) {
      map['observation_token'] = Variable<String>(observationToken);
    }
    return map;
  }

  ShoppingItemsCompanion toCompanion(bool nullToAbsent) {
    return ShoppingItemsCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      locale: Value(locale),
      quantityDecimal: quantityDecimal == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityDecimal),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      quantityText: quantityText == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityText),
      departmentId: Value(departmentId),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      insertionOrder: Value(insertionOrder),
      checkedOrder: checkedOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedOrder),
      purchasedAt: purchasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasedAt),
      legacyPurchaseTrackedFrom:
          legacyPurchaseTrackedFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(legacyPurchaseTrackedFrom),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      source: Value(source),
      ocrSourceKey: ocrSourceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrSourceKey),
      observationToken: observationToken == null && nullToAbsent
          ? const Value.absent()
          : Value(observationToken),
    );
  }

  factory ShoppingItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingItem(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      locale: serializer.fromJson<String>(json['locale']),
      quantityDecimal: serializer.fromJson<String?>(json['quantityDecimal']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      quantityText: serializer.fromJson<String?>(json['quantityText']),
      departmentId: $ShoppingItemsTable.$converterdepartmentId.fromJson(
        serializer.fromJson<String>(json['departmentId']),
      ),
      storeId: serializer.fromJson<String?>(json['storeId']),
      insertionOrder: serializer.fromJson<int>(json['insertionOrder']),
      checkedOrder: serializer.fromJson<int?>(json['checkedOrder']),
      purchasedAt: serializer.fromJson<DateTime?>(json['purchasedAt']),
      legacyPurchaseTrackedFrom: serializer.fromJson<DateTime?>(
        json['legacyPurchaseTrackedFrom'],
      ),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      source: $ShoppingItemsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      ocrSourceKey: serializer.fromJson<String?>(json['ocrSourceKey']),
      observationToken: serializer.fromJson<String?>(json['observationToken']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'locale': serializer.toJson<String>(locale),
      'quantityDecimal': serializer.toJson<String?>(quantityDecimal),
      'unitId': serializer.toJson<String?>(unitId),
      'quantityText': serializer.toJson<String?>(quantityText),
      'departmentId': serializer.toJson<String>(
        $ShoppingItemsTable.$converterdepartmentId.toJson(departmentId),
      ),
      'storeId': serializer.toJson<String?>(storeId),
      'insertionOrder': serializer.toJson<int>(insertionOrder),
      'checkedOrder': serializer.toJson<int?>(checkedOrder),
      'purchasedAt': serializer.toJson<DateTime?>(purchasedAt),
      'legacyPurchaseTrackedFrom': serializer.toJson<DateTime?>(
        legacyPurchaseTrackedFrom,
      ),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'source': serializer.toJson<String>(
        $ShoppingItemsTable.$convertersource.toJson(source),
      ),
      'ocrSourceKey': serializer.toJson<String?>(ocrSourceKey),
      'observationToken': serializer.toJson<String?>(observationToken),
    };
  }

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? normalizedName,
    String? locale,
    Value<String?> quantityDecimal = const Value.absent(),
    Value<String?> unitId = const Value.absent(),
    Value<String?> quantityText = const Value.absent(),
    DepartmentId? departmentId,
    Value<String?> storeId = const Value.absent(),
    int? insertionOrder,
    Value<int?> checkedOrder = const Value.absent(),
    Value<DateTime?> purchasedAt = const Value.absent(),
    Value<DateTime?> legacyPurchaseTrackedFrom = const Value.absent(),
    Value<DateTime?> archivedAt = const Value.absent(),
    ShoppingItemSource? source,
    Value<String?> ocrSourceKey = const Value.absent(),
    Value<String?> observationToken = const Value.absent(),
  }) => ShoppingItem(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    locale: locale ?? this.locale,
    quantityDecimal: quantityDecimal.present
        ? quantityDecimal.value
        : this.quantityDecimal,
    unitId: unitId.present ? unitId.value : this.unitId,
    quantityText: quantityText.present ? quantityText.value : this.quantityText,
    departmentId: departmentId ?? this.departmentId,
    storeId: storeId.present ? storeId.value : this.storeId,
    insertionOrder: insertionOrder ?? this.insertionOrder,
    checkedOrder: checkedOrder.present ? checkedOrder.value : this.checkedOrder,
    purchasedAt: purchasedAt.present ? purchasedAt.value : this.purchasedAt,
    legacyPurchaseTrackedFrom: legacyPurchaseTrackedFrom.present
        ? legacyPurchaseTrackedFrom.value
        : this.legacyPurchaseTrackedFrom,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    source: source ?? this.source,
    ocrSourceKey: ocrSourceKey.present ? ocrSourceKey.value : this.ocrSourceKey,
    observationToken: observationToken.present
        ? observationToken.value
        : this.observationToken,
  );
  ShoppingItem copyWithCompanion(ShoppingItemsCompanion data) {
    return ShoppingItem(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      locale: data.locale.present ? data.locale.value : this.locale,
      quantityDecimal: data.quantityDecimal.present
          ? data.quantityDecimal.value
          : this.quantityDecimal,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      quantityText: data.quantityText.present
          ? data.quantityText.value
          : this.quantityText,
      departmentId: data.departmentId.present
          ? data.departmentId.value
          : this.departmentId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      insertionOrder: data.insertionOrder.present
          ? data.insertionOrder.value
          : this.insertionOrder,
      checkedOrder: data.checkedOrder.present
          ? data.checkedOrder.value
          : this.checkedOrder,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      legacyPurchaseTrackedFrom: data.legacyPurchaseTrackedFrom.present
          ? data.legacyPurchaseTrackedFrom.value
          : this.legacyPurchaseTrackedFrom,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      source: data.source.present ? data.source.value : this.source,
      ocrSourceKey: data.ocrSourceKey.present
          ? data.ocrSourceKey.value
          : this.ocrSourceKey,
      observationToken: data.observationToken.present
          ? data.observationToken.value
          : this.observationToken,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItem(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('locale: $locale, ')
          ..write('quantityDecimal: $quantityDecimal, ')
          ..write('unitId: $unitId, ')
          ..write('quantityText: $quantityText, ')
          ..write('departmentId: $departmentId, ')
          ..write('storeId: $storeId, ')
          ..write('insertionOrder: $insertionOrder, ')
          ..write('checkedOrder: $checkedOrder, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('legacyPurchaseTrackedFrom: $legacyPurchaseTrackedFrom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('source: $source, ')
          ..write('ocrSourceKey: $ocrSourceKey, ')
          ..write('observationToken: $observationToken')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    normalizedName,
    locale,
    quantityDecimal,
    unitId,
    quantityText,
    departmentId,
    storeId,
    insertionOrder,
    checkedOrder,
    purchasedAt,
    legacyPurchaseTrackedFrom,
    archivedAt,
    source,
    ocrSourceKey,
    observationToken,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingItem &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.locale == this.locale &&
          other.quantityDecimal == this.quantityDecimal &&
          other.unitId == this.unitId &&
          other.quantityText == this.quantityText &&
          other.departmentId == this.departmentId &&
          other.storeId == this.storeId &&
          other.insertionOrder == this.insertionOrder &&
          other.checkedOrder == this.checkedOrder &&
          other.purchasedAt == this.purchasedAt &&
          other.legacyPurchaseTrackedFrom == this.legacyPurchaseTrackedFrom &&
          other.archivedAt == this.archivedAt &&
          other.source == this.source &&
          other.ocrSourceKey == this.ocrSourceKey &&
          other.observationToken == this.observationToken);
}

class ShoppingItemsCompanion extends UpdateCompanion<ShoppingItem> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String> locale;
  final Value<String?> quantityDecimal;
  final Value<String?> unitId;
  final Value<String?> quantityText;
  final Value<DepartmentId> departmentId;
  final Value<String?> storeId;
  final Value<int> insertionOrder;
  final Value<int?> checkedOrder;
  final Value<DateTime?> purchasedAt;
  final Value<DateTime?> legacyPurchaseTrackedFrom;
  final Value<DateTime?> archivedAt;
  final Value<ShoppingItemSource> source;
  final Value<String?> ocrSourceKey;
  final Value<String?> observationToken;
  final Value<int> rowid;
  const ShoppingItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.locale = const Value.absent(),
    this.quantityDecimal = const Value.absent(),
    this.unitId = const Value.absent(),
    this.quantityText = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.insertionOrder = const Value.absent(),
    this.checkedOrder = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.legacyPurchaseTrackedFrom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.ocrSourceKey = const Value.absent(),
    this.observationToken = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShoppingItemsCompanion.insert({
    required String id,
    required String name,
    required String normalizedName,
    required String locale,
    this.quantityDecimal = const Value.absent(),
    this.unitId = const Value.absent(),
    this.quantityText = const Value.absent(),
    required DepartmentId departmentId,
    this.storeId = const Value.absent(),
    required int insertionOrder,
    this.checkedOrder = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.legacyPurchaseTrackedFrom = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.ocrSourceKey = const Value.absent(),
    this.observationToken = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       normalizedName = Value(normalizedName),
       locale = Value(locale),
       departmentId = Value(departmentId),
       insertionOrder = Value(insertionOrder);
  static Insertable<ShoppingItem> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? locale,
    Expression<String>? quantityDecimal,
    Expression<String>? unitId,
    Expression<String>? quantityText,
    Expression<String>? departmentId,
    Expression<String>? storeId,
    Expression<int>? insertionOrder,
    Expression<int>? checkedOrder,
    Expression<DateTime>? purchasedAt,
    Expression<DateTime>? legacyPurchaseTrackedFrom,
    Expression<DateTime>? archivedAt,
    Expression<String>? source,
    Expression<String>? ocrSourceKey,
    Expression<String>? observationToken,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (locale != null) 'locale': locale,
      if (quantityDecimal != null) 'quantity_decimal': quantityDecimal,
      if (unitId != null) 'unit_id': unitId,
      if (quantityText != null) 'quantity_text': quantityText,
      if (departmentId != null) 'department_id': departmentId,
      if (storeId != null) 'store_id': storeId,
      if (insertionOrder != null) 'insertion_order': insertionOrder,
      if (checkedOrder != null) 'checked_order': checkedOrder,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (legacyPurchaseTrackedFrom != null)
        'legacy_purchase_tracked_from': legacyPurchaseTrackedFrom,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (source != null) 'source': source,
      if (ocrSourceKey != null) 'ocr_source_key': ocrSourceKey,
      if (observationToken != null) 'observation_token': observationToken,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShoppingItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String>? locale,
    Value<String?>? quantityDecimal,
    Value<String?>? unitId,
    Value<String?>? quantityText,
    Value<DepartmentId>? departmentId,
    Value<String?>? storeId,
    Value<int>? insertionOrder,
    Value<int?>? checkedOrder,
    Value<DateTime?>? purchasedAt,
    Value<DateTime?>? legacyPurchaseTrackedFrom,
    Value<DateTime?>? archivedAt,
    Value<ShoppingItemSource>? source,
    Value<String?>? ocrSourceKey,
    Value<String?>? observationToken,
    Value<int>? rowid,
  }) {
    return ShoppingItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      locale: locale ?? this.locale,
      quantityDecimal: quantityDecimal ?? this.quantityDecimal,
      unitId: unitId ?? this.unitId,
      quantityText: quantityText ?? this.quantityText,
      departmentId: departmentId ?? this.departmentId,
      storeId: storeId ?? this.storeId,
      insertionOrder: insertionOrder ?? this.insertionOrder,
      checkedOrder: checkedOrder ?? this.checkedOrder,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      legacyPurchaseTrackedFrom:
          legacyPurchaseTrackedFrom ?? this.legacyPurchaseTrackedFrom,
      archivedAt: archivedAt ?? this.archivedAt,
      source: source ?? this.source,
      ocrSourceKey: ocrSourceKey ?? this.ocrSourceKey,
      observationToken: observationToken ?? this.observationToken,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (quantityDecimal.present) {
      map['quantity_decimal'] = Variable<String>(quantityDecimal.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (quantityText.present) {
      map['quantity_text'] = Variable<String>(quantityText.value);
    }
    if (departmentId.present) {
      map['department_id'] = Variable<String>(
        $ShoppingItemsTable.$converterdepartmentId.toSql(departmentId.value),
      );
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (insertionOrder.present) {
      map['insertion_order'] = Variable<int>(insertionOrder.value);
    }
    if (checkedOrder.present) {
      map['checked_order'] = Variable<int>(checkedOrder.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    if (legacyPurchaseTrackedFrom.present) {
      map['legacy_purchase_tracked_from'] = Variable<DateTime>(
        legacyPurchaseTrackedFrom.value,
      );
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ShoppingItemsTable.$convertersource.toSql(source.value),
      );
    }
    if (ocrSourceKey.present) {
      map['ocr_source_key'] = Variable<String>(ocrSourceKey.value);
    }
    if (observationToken.present) {
      map['observation_token'] = Variable<String>(observationToken.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('locale: $locale, ')
          ..write('quantityDecimal: $quantityDecimal, ')
          ..write('unitId: $unitId, ')
          ..write('quantityText: $quantityText, ')
          ..write('departmentId: $departmentId, ')
          ..write('storeId: $storeId, ')
          ..write('insertionOrder: $insertionOrder, ')
          ..write('checkedOrder: $checkedOrder, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('legacyPurchaseTrackedFrom: $legacyPurchaseTrackedFrom, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('source: $source, ')
          ..write('ocrSourceKey: $ocrSourceKey, ')
          ..write('observationToken: $observationToken, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShoppingStatesTable extends ShoppingStates
    with TableInfo<$ShoppingStatesTable, ShoppingState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShoppingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedItemMeta = const VerificationMeta(
    'deletedItem',
  );
  @override
  late final GeneratedColumn<String> deletedItem = GeneratedColumn<String>(
    'deleted_item',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sequence, deletedItem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shopping_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShoppingState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('deleted_item')) {
      context.handle(
        _deletedItemMeta,
        deletedItem.isAcceptableOrUnknown(
          data['deleted_item']!,
          _deletedItemMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShoppingState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShoppingState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      deletedItem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_item'],
      ),
    );
  }

  @override
  $ShoppingStatesTable createAlias(String alias) {
    return $ShoppingStatesTable(attachedDatabase, alias);
  }
}

class ShoppingState extends DataClass implements Insertable<ShoppingState> {
  final int id;
  final int sequence;
  final String? deletedItem;
  const ShoppingState({
    required this.id,
    required this.sequence,
    this.deletedItem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sequence'] = Variable<int>(sequence);
    if (!nullToAbsent || deletedItem != null) {
      map['deleted_item'] = Variable<String>(deletedItem);
    }
    return map;
  }

  ShoppingStatesCompanion toCompanion(bool nullToAbsent) {
    return ShoppingStatesCompanion(
      id: Value(id),
      sequence: Value(sequence),
      deletedItem: deletedItem == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedItem),
    );
  }

  factory ShoppingState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShoppingState(
      id: serializer.fromJson<int>(json['id']),
      sequence: serializer.fromJson<int>(json['sequence']),
      deletedItem: serializer.fromJson<String?>(json['deletedItem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sequence': serializer.toJson<int>(sequence),
      'deletedItem': serializer.toJson<String?>(deletedItem),
    };
  }

  ShoppingState copyWith({
    int? id,
    int? sequence,
    Value<String?> deletedItem = const Value.absent(),
  }) => ShoppingState(
    id: id ?? this.id,
    sequence: sequence ?? this.sequence,
    deletedItem: deletedItem.present ? deletedItem.value : this.deletedItem,
  );
  ShoppingState copyWithCompanion(ShoppingStatesCompanion data) {
    return ShoppingState(
      id: data.id.present ? data.id.value : this.id,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      deletedItem: data.deletedItem.present
          ? data.deletedItem.value
          : this.deletedItem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingState(')
          ..write('id: $id, ')
          ..write('sequence: $sequence, ')
          ..write('deletedItem: $deletedItem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sequence, deletedItem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShoppingState &&
          other.id == this.id &&
          other.sequence == this.sequence &&
          other.deletedItem == this.deletedItem);
}

class ShoppingStatesCompanion extends UpdateCompanion<ShoppingState> {
  final Value<int> id;
  final Value<int> sequence;
  final Value<String?> deletedItem;
  const ShoppingStatesCompanion({
    this.id = const Value.absent(),
    this.sequence = const Value.absent(),
    this.deletedItem = const Value.absent(),
  });
  ShoppingStatesCompanion.insert({
    this.id = const Value.absent(),
    required int sequence,
    this.deletedItem = const Value.absent(),
  }) : sequence = Value(sequence);
  static Insertable<ShoppingState> custom({
    Expression<int>? id,
    Expression<int>? sequence,
    Expression<String>? deletedItem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sequence != null) 'sequence': sequence,
      if (deletedItem != null) 'deleted_item': deletedItem,
    });
  }

  ShoppingStatesCompanion copyWith({
    Value<int>? id,
    Value<int>? sequence,
    Value<String?>? deletedItem,
  }) {
    return ShoppingStatesCompanion(
      id: id ?? this.id,
      sequence: sequence ?? this.sequence,
      deletedItem: deletedItem ?? this.deletedItem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (deletedItem.present) {
      map['deleted_item'] = Variable<String>(deletedItem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShoppingStatesCompanion(')
          ..write('id: $id, ')
          ..write('sequence: $sequence, ')
          ..write('deletedItem: $deletedItem')
          ..write(')'))
        .toString();
  }
}

class $OcrImportStatesTable extends OcrImportStates
    with TableInfo<$OcrImportStatesTable, OcrImportState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OcrImportStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingBatchMeta = const VerificationMeta(
    'pendingBatch',
  );
  @override
  late final GeneratedColumn<String> pendingBatch = GeneratedColumn<String>(
    'pending_batch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issuesMeta = const VerificationMeta('issues');
  @override
  late final GeneratedColumn<String> issues = GeneratedColumn<String>(
    'issues',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, pendingBatch, issues, snapshot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ocr_import_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<OcrImportState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pending_batch')) {
      context.handle(
        _pendingBatchMeta,
        pendingBatch.isAcceptableOrUnknown(
          data['pending_batch']!,
          _pendingBatchMeta,
        ),
      );
    }
    if (data.containsKey('issues')) {
      context.handle(
        _issuesMeta,
        issues.isAcceptableOrUnknown(data['issues']!, _issuesMeta),
      );
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OcrImportState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OcrImportState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pendingBatch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_batch'],
      ),
      issues: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issues'],
      ),
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      ),
    );
  }

  @override
  $OcrImportStatesTable createAlias(String alias) {
    return $OcrImportStatesTable(attachedDatabase, alias);
  }
}

class OcrImportState extends DataClass implements Insertable<OcrImportState> {
  final int id;
  final String? pendingBatch;
  final String? issues;
  final String? snapshot;
  const OcrImportState({
    required this.id,
    this.pendingBatch,
    this.issues,
    this.snapshot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || pendingBatch != null) {
      map['pending_batch'] = Variable<String>(pendingBatch);
    }
    if (!nullToAbsent || issues != null) {
      map['issues'] = Variable<String>(issues);
    }
    if (!nullToAbsent || snapshot != null) {
      map['snapshot'] = Variable<String>(snapshot);
    }
    return map;
  }

  OcrImportStatesCompanion toCompanion(bool nullToAbsent) {
    return OcrImportStatesCompanion(
      id: Value(id),
      pendingBatch: pendingBatch == null && nullToAbsent
          ? const Value.absent()
          : Value(pendingBatch),
      issues: issues == null && nullToAbsent
          ? const Value.absent()
          : Value(issues),
      snapshot: snapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshot),
    );
  }

  factory OcrImportState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OcrImportState(
      id: serializer.fromJson<int>(json['id']),
      pendingBatch: serializer.fromJson<String?>(json['pendingBatch']),
      issues: serializer.fromJson<String?>(json['issues']),
      snapshot: serializer.fromJson<String?>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pendingBatch': serializer.toJson<String?>(pendingBatch),
      'issues': serializer.toJson<String?>(issues),
      'snapshot': serializer.toJson<String?>(snapshot),
    };
  }

  OcrImportState copyWith({
    int? id,
    Value<String?> pendingBatch = const Value.absent(),
    Value<String?> issues = const Value.absent(),
    Value<String?> snapshot = const Value.absent(),
  }) => OcrImportState(
    id: id ?? this.id,
    pendingBatch: pendingBatch.present ? pendingBatch.value : this.pendingBatch,
    issues: issues.present ? issues.value : this.issues,
    snapshot: snapshot.present ? snapshot.value : this.snapshot,
  );
  OcrImportState copyWithCompanion(OcrImportStatesCompanion data) {
    return OcrImportState(
      id: data.id.present ? data.id.value : this.id,
      pendingBatch: data.pendingBatch.present
          ? data.pendingBatch.value
          : this.pendingBatch,
      issues: data.issues.present ? data.issues.value : this.issues,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OcrImportState(')
          ..write('id: $id, ')
          ..write('pendingBatch: $pendingBatch, ')
          ..write('issues: $issues, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pendingBatch, issues, snapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OcrImportState &&
          other.id == this.id &&
          other.pendingBatch == this.pendingBatch &&
          other.issues == this.issues &&
          other.snapshot == this.snapshot);
}

class OcrImportStatesCompanion extends UpdateCompanion<OcrImportState> {
  final Value<int> id;
  final Value<String?> pendingBatch;
  final Value<String?> issues;
  final Value<String?> snapshot;
  const OcrImportStatesCompanion({
    this.id = const Value.absent(),
    this.pendingBatch = const Value.absent(),
    this.issues = const Value.absent(),
    this.snapshot = const Value.absent(),
  });
  OcrImportStatesCompanion.insert({
    this.id = const Value.absent(),
    this.pendingBatch = const Value.absent(),
    this.issues = const Value.absent(),
    this.snapshot = const Value.absent(),
  });
  static Insertable<OcrImportState> custom({
    Expression<int>? id,
    Expression<String>? pendingBatch,
    Expression<String>? issues,
    Expression<String>? snapshot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pendingBatch != null) 'pending_batch': pendingBatch,
      if (issues != null) 'issues': issues,
      if (snapshot != null) 'snapshot': snapshot,
    });
  }

  OcrImportStatesCompanion copyWith({
    Value<int>? id,
    Value<String?>? pendingBatch,
    Value<String?>? issues,
    Value<String?>? snapshot,
  }) {
    return OcrImportStatesCompanion(
      id: id ?? this.id,
      pendingBatch: pendingBatch ?? this.pendingBatch,
      issues: issues ?? this.issues,
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pendingBatch.present) {
      map['pending_batch'] = Variable<String>(pendingBatch.value);
    }
    if (issues.present) {
      map['issues'] = Variable<String>(issues.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OcrImportStatesCompanion(')
          ..write('id: $id, ')
          ..write('pendingBatch: $pendingBatch, ')
          ..write('issues: $issues, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OcrImportMode, String>
  ocrImportMode = GeneratedColumn<String>(
    'ocr_import_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<OcrImportMode>($PreferencesTable.$converterocrImportMode);
  static const VerificationMeta _autoAssignStoresMeta = const VerificationMeta(
    'autoAssignStores',
  );
  @override
  late final GeneratedColumn<bool> autoAssignStores = GeneratedColumn<bool>(
    'auto_assign_stores',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_assign_stores" IN (0, 1))',
    ),
  );
  static const VerificationMeta _checkUpdatesOnStartupMeta =
      const VerificationMeta('checkUpdatesOnStartup');
  @override
  late final GeneratedColumn<bool> checkUpdatesOnStartup =
      GeneratedColumn<bool>(
        'check_updates_on_startup',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("check_updates_on_startup" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ocrImportMode,
    autoAssignStores,
    checkUpdatesOnStartup,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('auto_assign_stores')) {
      context.handle(
        _autoAssignStoresMeta,
        autoAssignStores.isAcceptableOrUnknown(
          data['auto_assign_stores']!,
          _autoAssignStoresMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_autoAssignStoresMeta);
    }
    if (data.containsKey('check_updates_on_startup')) {
      context.handle(
        _checkUpdatesOnStartupMeta,
        checkUpdatesOnStartup.isAcceptableOrUnknown(
          data['check_updates_on_startup']!,
          _checkUpdatesOnStartupMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ocrImportMode: $PreferencesTable.$converterocrImportMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ocr_import_mode'],
        )!,
      ),
      autoAssignStores: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_assign_stores'],
      )!,
      checkUpdatesOnStartup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_updates_on_startup'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OcrImportMode, String, String>
  $converterocrImportMode = const EnumNameConverter<OcrImportMode>(
    OcrImportMode.values,
  );
}

class Preference extends DataClass implements Insertable<Preference> {
  final int id;
  final OcrImportMode ocrImportMode;
  final bool autoAssignStores;
  final bool checkUpdatesOnStartup;
  const Preference({
    required this.id,
    required this.ocrImportMode,
    required this.autoAssignStores,
    required this.checkUpdatesOnStartup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['ocr_import_mode'] = Variable<String>(
        $PreferencesTable.$converterocrImportMode.toSql(ocrImportMode),
      );
    }
    map['auto_assign_stores'] = Variable<bool>(autoAssignStores);
    map['check_updates_on_startup'] = Variable<bool>(checkUpdatesOnStartup);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: Value(id),
      ocrImportMode: Value(ocrImportMode),
      autoAssignStores: Value(autoAssignStores),
      checkUpdatesOnStartup: Value(checkUpdatesOnStartup),
    );
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      id: serializer.fromJson<int>(json['id']),
      ocrImportMode: $PreferencesTable.$converterocrImportMode.fromJson(
        serializer.fromJson<String>(json['ocrImportMode']),
      ),
      autoAssignStores: serializer.fromJson<bool>(json['autoAssignStores']),
      checkUpdatesOnStartup: serializer.fromJson<bool>(
        json['checkUpdatesOnStartup'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ocrImportMode': serializer.toJson<String>(
        $PreferencesTable.$converterocrImportMode.toJson(ocrImportMode),
      ),
      'autoAssignStores': serializer.toJson<bool>(autoAssignStores),
      'checkUpdatesOnStartup': serializer.toJson<bool>(checkUpdatesOnStartup),
    };
  }

  Preference copyWith({
    int? id,
    OcrImportMode? ocrImportMode,
    bool? autoAssignStores,
    bool? checkUpdatesOnStartup,
  }) => Preference(
    id: id ?? this.id,
    ocrImportMode: ocrImportMode ?? this.ocrImportMode,
    autoAssignStores: autoAssignStores ?? this.autoAssignStores,
    checkUpdatesOnStartup: checkUpdatesOnStartup ?? this.checkUpdatesOnStartup,
  );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      id: data.id.present ? data.id.value : this.id,
      ocrImportMode: data.ocrImportMode.present
          ? data.ocrImportMode.value
          : this.ocrImportMode,
      autoAssignStores: data.autoAssignStores.present
          ? data.autoAssignStores.value
          : this.autoAssignStores,
      checkUpdatesOnStartup: data.checkUpdatesOnStartup.present
          ? data.checkUpdatesOnStartup.value
          : this.checkUpdatesOnStartup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('ocrImportMode: $ocrImportMode, ')
          ..write('autoAssignStores: $autoAssignStores, ')
          ..write('checkUpdatesOnStartup: $checkUpdatesOnStartup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ocrImportMode, autoAssignStores, checkUpdatesOnStartup);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.ocrImportMode == this.ocrImportMode &&
          other.autoAssignStores == this.autoAssignStores &&
          other.checkUpdatesOnStartup == this.checkUpdatesOnStartup);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<int> id;
  final Value<OcrImportMode> ocrImportMode;
  final Value<bool> autoAssignStores;
  final Value<bool> checkUpdatesOnStartup;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.ocrImportMode = const Value.absent(),
    this.autoAssignStores = const Value.absent(),
    this.checkUpdatesOnStartup = const Value.absent(),
  });
  PreferencesCompanion.insert({
    this.id = const Value.absent(),
    required OcrImportMode ocrImportMode,
    required bool autoAssignStores,
    this.checkUpdatesOnStartup = const Value.absent(),
  }) : ocrImportMode = Value(ocrImportMode),
       autoAssignStores = Value(autoAssignStores);
  static Insertable<Preference> custom({
    Expression<int>? id,
    Expression<String>? ocrImportMode,
    Expression<bool>? autoAssignStores,
    Expression<bool>? checkUpdatesOnStartup,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ocrImportMode != null) 'ocr_import_mode': ocrImportMode,
      if (autoAssignStores != null) 'auto_assign_stores': autoAssignStores,
      if (checkUpdatesOnStartup != null)
        'check_updates_on_startup': checkUpdatesOnStartup,
    });
  }

  PreferencesCompanion copyWith({
    Value<int>? id,
    Value<OcrImportMode>? ocrImportMode,
    Value<bool>? autoAssignStores,
    Value<bool>? checkUpdatesOnStartup,
  }) {
    return PreferencesCompanion(
      id: id ?? this.id,
      ocrImportMode: ocrImportMode ?? this.ocrImportMode,
      autoAssignStores: autoAssignStores ?? this.autoAssignStores,
      checkUpdatesOnStartup:
          checkUpdatesOnStartup ?? this.checkUpdatesOnStartup,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ocrImportMode.present) {
      map['ocr_import_mode'] = Variable<String>(
        $PreferencesTable.$converterocrImportMode.toSql(ocrImportMode.value),
      );
    }
    if (autoAssignStores.present) {
      map['auto_assign_stores'] = Variable<bool>(autoAssignStores.value);
    }
    if (checkUpdatesOnStartup.present) {
      map['check_updates_on_startup'] = Variable<bool>(
        checkUpdatesOnStartup.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('id: $id, ')
          ..write('ocrImportMode: $ocrImportMode, ')
          ..write('autoAssignStores: $autoAssignStores, ')
          ..write('checkUpdatesOnStartup: $checkUpdatesOnStartup')
          ..write(')'))
        .toString();
  }
}

class $StoreAssociationsTable extends StoreAssociations
    with TableInfo<$StoreAssociationsTable, StoreAssociation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreAssociationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productKeyMeta = const VerificationMeta(
    'productKey',
  );
  @override
  late final GeneratedColumn<String> productKey = GeneratedColumn<String>(
    'product_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedStoreIdMeta = const VerificationMeta(
    'pinnedStoreId',
  );
  @override
  late final GeneratedColumn<String> pinnedStoreId = GeneratedColumn<String>(
    'pinned_store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [locale, productKey, pinnedStoreId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_associations';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreAssociation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('product_key')) {
      context.handle(
        _productKeyMeta,
        productKey.isAcceptableOrUnknown(data['product_key']!, _productKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_productKeyMeta);
    }
    if (data.containsKey('pinned_store_id')) {
      context.handle(
        _pinnedStoreIdMeta,
        pinnedStoreId.isAcceptableOrUnknown(
          data['pinned_store_id']!,
          _pinnedStoreIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locale, productKey};
  @override
  StoreAssociation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreAssociation(
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      productKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_key'],
      )!,
      pinnedStoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pinned_store_id'],
      ),
    );
  }

  @override
  $StoreAssociationsTable createAlias(String alias) {
    return $StoreAssociationsTable(attachedDatabase, alias);
  }
}

class StoreAssociation extends DataClass
    implements Insertable<StoreAssociation> {
  final String locale;
  final String productKey;
  final String? pinnedStoreId;
  const StoreAssociation({
    required this.locale,
    required this.productKey,
    this.pinnedStoreId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['locale'] = Variable<String>(locale);
    map['product_key'] = Variable<String>(productKey);
    if (!nullToAbsent || pinnedStoreId != null) {
      map['pinned_store_id'] = Variable<String>(pinnedStoreId);
    }
    return map;
  }

  StoreAssociationsCompanion toCompanion(bool nullToAbsent) {
    return StoreAssociationsCompanion(
      locale: Value(locale),
      productKey: Value(productKey),
      pinnedStoreId: pinnedStoreId == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedStoreId),
    );
  }

  factory StoreAssociation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreAssociation(
      locale: serializer.fromJson<String>(json['locale']),
      productKey: serializer.fromJson<String>(json['productKey']),
      pinnedStoreId: serializer.fromJson<String?>(json['pinnedStoreId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locale': serializer.toJson<String>(locale),
      'productKey': serializer.toJson<String>(productKey),
      'pinnedStoreId': serializer.toJson<String?>(pinnedStoreId),
    };
  }

  StoreAssociation copyWith({
    String? locale,
    String? productKey,
    Value<String?> pinnedStoreId = const Value.absent(),
  }) => StoreAssociation(
    locale: locale ?? this.locale,
    productKey: productKey ?? this.productKey,
    pinnedStoreId: pinnedStoreId.present
        ? pinnedStoreId.value
        : this.pinnedStoreId,
  );
  StoreAssociation copyWithCompanion(StoreAssociationsCompanion data) {
    return StoreAssociation(
      locale: data.locale.present ? data.locale.value : this.locale,
      productKey: data.productKey.present
          ? data.productKey.value
          : this.productKey,
      pinnedStoreId: data.pinnedStoreId.present
          ? data.pinnedStoreId.value
          : this.pinnedStoreId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreAssociation(')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('pinnedStoreId: $pinnedStoreId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(locale, productKey, pinnedStoreId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreAssociation &&
          other.locale == this.locale &&
          other.productKey == this.productKey &&
          other.pinnedStoreId == this.pinnedStoreId);
}

class StoreAssociationsCompanion extends UpdateCompanion<StoreAssociation> {
  final Value<String> locale;
  final Value<String> productKey;
  final Value<String?> pinnedStoreId;
  final Value<int> rowid;
  const StoreAssociationsCompanion({
    this.locale = const Value.absent(),
    this.productKey = const Value.absent(),
    this.pinnedStoreId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreAssociationsCompanion.insert({
    required String locale,
    required String productKey,
    this.pinnedStoreId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : locale = Value(locale),
       productKey = Value(productKey);
  static Insertable<StoreAssociation> custom({
    Expression<String>? locale,
    Expression<String>? productKey,
    Expression<String>? pinnedStoreId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (locale != null) 'locale': locale,
      if (productKey != null) 'product_key': productKey,
      if (pinnedStoreId != null) 'pinned_store_id': pinnedStoreId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreAssociationsCompanion copyWith({
    Value<String>? locale,
    Value<String>? productKey,
    Value<String?>? pinnedStoreId,
    Value<int>? rowid,
  }) {
    return StoreAssociationsCompanion(
      locale: locale ?? this.locale,
      productKey: productKey ?? this.productKey,
      pinnedStoreId: pinnedStoreId ?? this.pinnedStoreId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (productKey.present) {
      map['product_key'] = Variable<String>(productKey.value);
    }
    if (pinnedStoreId.present) {
      map['pinned_store_id'] = Variable<String>(pinnedStoreId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreAssociationsCompanion(')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('pinnedStoreId: $pinnedStoreId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoreObservationsTable extends StoreObservations
    with TableInfo<$StoreObservationsTable, StoreObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productKeyMeta = const VerificationMeta(
    'productKey',
  );
  @override
  late final GeneratedColumn<String> productKey = GeneratedColumn<String>(
    'product_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _observationOrderMeta = const VerificationMeta(
    'observationOrder',
  );
  @override
  late final GeneratedColumn<int> observationOrder = GeneratedColumn<int>(
    'observation_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    token,
    locale,
    productKey,
    storeId,
    observationOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreObservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('product_key')) {
      context.handle(
        _productKeyMeta,
        productKey.isAcceptableOrUnknown(data['product_key']!, _productKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_productKeyMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('observation_order')) {
      context.handle(
        _observationOrderMeta,
        observationOrder.isAcceptableOrUnknown(
          data['observation_order']!,
          _observationOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observationOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {token};
  @override
  StoreObservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreObservation(
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      productKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_key'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      ),
      observationOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observation_order'],
      )!,
    );
  }

  @override
  $StoreObservationsTable createAlias(String alias) {
    return $StoreObservationsTable(attachedDatabase, alias);
  }
}

class StoreObservation extends DataClass
    implements Insertable<StoreObservation> {
  final String token;
  final String locale;
  final String productKey;
  final String? storeId;
  final int observationOrder;
  const StoreObservation({
    required this.token,
    required this.locale,
    required this.productKey,
    this.storeId,
    required this.observationOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['token'] = Variable<String>(token);
    map['locale'] = Variable<String>(locale);
    map['product_key'] = Variable<String>(productKey);
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<String>(storeId);
    }
    map['observation_order'] = Variable<int>(observationOrder);
    return map;
  }

  StoreObservationsCompanion toCompanion(bool nullToAbsent) {
    return StoreObservationsCompanion(
      token: Value(token),
      locale: Value(locale),
      productKey: Value(productKey),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      observationOrder: Value(observationOrder),
    );
  }

  factory StoreObservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreObservation(
      token: serializer.fromJson<String>(json['token']),
      locale: serializer.fromJson<String>(json['locale']),
      productKey: serializer.fromJson<String>(json['productKey']),
      storeId: serializer.fromJson<String?>(json['storeId']),
      observationOrder: serializer.fromJson<int>(json['observationOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'token': serializer.toJson<String>(token),
      'locale': serializer.toJson<String>(locale),
      'productKey': serializer.toJson<String>(productKey),
      'storeId': serializer.toJson<String?>(storeId),
      'observationOrder': serializer.toJson<int>(observationOrder),
    };
  }

  StoreObservation copyWith({
    String? token,
    String? locale,
    String? productKey,
    Value<String?> storeId = const Value.absent(),
    int? observationOrder,
  }) => StoreObservation(
    token: token ?? this.token,
    locale: locale ?? this.locale,
    productKey: productKey ?? this.productKey,
    storeId: storeId.present ? storeId.value : this.storeId,
    observationOrder: observationOrder ?? this.observationOrder,
  );
  StoreObservation copyWithCompanion(StoreObservationsCompanion data) {
    return StoreObservation(
      token: data.token.present ? data.token.value : this.token,
      locale: data.locale.present ? data.locale.value : this.locale,
      productKey: data.productKey.present
          ? data.productKey.value
          : this.productKey,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      observationOrder: data.observationOrder.present
          ? data.observationOrder.value
          : this.observationOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreObservation(')
          ..write('token: $token, ')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('storeId: $storeId, ')
          ..write('observationOrder: $observationOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(token, locale, productKey, storeId, observationOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreObservation &&
          other.token == this.token &&
          other.locale == this.locale &&
          other.productKey == this.productKey &&
          other.storeId == this.storeId &&
          other.observationOrder == this.observationOrder);
}

class StoreObservationsCompanion extends UpdateCompanion<StoreObservation> {
  final Value<String> token;
  final Value<String> locale;
  final Value<String> productKey;
  final Value<String?> storeId;
  final Value<int> observationOrder;
  final Value<int> rowid;
  const StoreObservationsCompanion({
    this.token = const Value.absent(),
    this.locale = const Value.absent(),
    this.productKey = const Value.absent(),
    this.storeId = const Value.absent(),
    this.observationOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreObservationsCompanion.insert({
    required String token,
    required String locale,
    required String productKey,
    this.storeId = const Value.absent(),
    required int observationOrder,
    this.rowid = const Value.absent(),
  }) : token = Value(token),
       locale = Value(locale),
       productKey = Value(productKey),
       observationOrder = Value(observationOrder);
  static Insertable<StoreObservation> custom({
    Expression<String>? token,
    Expression<String>? locale,
    Expression<String>? productKey,
    Expression<String>? storeId,
    Expression<int>? observationOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (token != null) 'token': token,
      if (locale != null) 'locale': locale,
      if (productKey != null) 'product_key': productKey,
      if (storeId != null) 'store_id': storeId,
      if (observationOrder != null) 'observation_order': observationOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreObservationsCompanion copyWith({
    Value<String>? token,
    Value<String>? locale,
    Value<String>? productKey,
    Value<String?>? storeId,
    Value<int>? observationOrder,
    Value<int>? rowid,
  }) {
    return StoreObservationsCompanion(
      token: token ?? this.token,
      locale: locale ?? this.locale,
      productKey: productKey ?? this.productKey,
      storeId: storeId ?? this.storeId,
      observationOrder: observationOrder ?? this.observationOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (productKey.present) {
      map['product_key'] = Variable<String>(productKey.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (observationOrder.present) {
      map['observation_order'] = Variable<int>(observationOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreObservationsCompanion(')
          ..write('token: $token, ')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('storeId: $storeId, ')
          ..write('observationOrder: $observationOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DepartmentOverridesTable extends DepartmentOverrides
    with TableInfo<$DepartmentOverridesTable, DepartmentOverride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepartmentOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productKeyMeta = const VerificationMeta(
    'productKey',
  );
  @override
  late final GeneratedColumn<String> productKey = GeneratedColumn<String>(
    'product_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DepartmentId, String>
  departmentId =
      GeneratedColumn<String>(
        'department_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES departments (id)',
        ),
      ).withConverter<DepartmentId>(
        $DepartmentOverridesTable.$converterdepartmentId,
      );
  @override
  List<GeneratedColumn> get $columns => [locale, productKey, departmentId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'department_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<DepartmentOverride> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('product_key')) {
      context.handle(
        _productKeyMeta,
        productKey.isAcceptableOrUnknown(data['product_key']!, _productKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_productKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locale, productKey};
  @override
  DepartmentOverride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DepartmentOverride(
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      productKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_key'],
      )!,
      departmentId: $DepartmentOverridesTable.$converterdepartmentId.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}department_id'],
        )!,
      ),
    );
  }

  @override
  $DepartmentOverridesTable createAlias(String alias) {
    return $DepartmentOverridesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DepartmentId, String, String>
  $converterdepartmentId = const EnumNameConverter<DepartmentId>(
    DepartmentId.values,
  );
}

class DepartmentOverride extends DataClass
    implements Insertable<DepartmentOverride> {
  final String locale;
  final String productKey;
  final DepartmentId departmentId;
  const DepartmentOverride({
    required this.locale,
    required this.productKey,
    required this.departmentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['locale'] = Variable<String>(locale);
    map['product_key'] = Variable<String>(productKey);
    {
      map['department_id'] = Variable<String>(
        $DepartmentOverridesTable.$converterdepartmentId.toSql(departmentId),
      );
    }
    return map;
  }

  DepartmentOverridesCompanion toCompanion(bool nullToAbsent) {
    return DepartmentOverridesCompanion(
      locale: Value(locale),
      productKey: Value(productKey),
      departmentId: Value(departmentId),
    );
  }

  factory DepartmentOverride.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DepartmentOverride(
      locale: serializer.fromJson<String>(json['locale']),
      productKey: serializer.fromJson<String>(json['productKey']),
      departmentId: $DepartmentOverridesTable.$converterdepartmentId.fromJson(
        serializer.fromJson<String>(json['departmentId']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locale': serializer.toJson<String>(locale),
      'productKey': serializer.toJson<String>(productKey),
      'departmentId': serializer.toJson<String>(
        $DepartmentOverridesTable.$converterdepartmentId.toJson(departmentId),
      ),
    };
  }

  DepartmentOverride copyWith({
    String? locale,
    String? productKey,
    DepartmentId? departmentId,
  }) => DepartmentOverride(
    locale: locale ?? this.locale,
    productKey: productKey ?? this.productKey,
    departmentId: departmentId ?? this.departmentId,
  );
  DepartmentOverride copyWithCompanion(DepartmentOverridesCompanion data) {
    return DepartmentOverride(
      locale: data.locale.present ? data.locale.value : this.locale,
      productKey: data.productKey.present
          ? data.productKey.value
          : this.productKey,
      departmentId: data.departmentId.present
          ? data.departmentId.value
          : this.departmentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DepartmentOverride(')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('departmentId: $departmentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(locale, productKey, departmentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DepartmentOverride &&
          other.locale == this.locale &&
          other.productKey == this.productKey &&
          other.departmentId == this.departmentId);
}

class DepartmentOverridesCompanion extends UpdateCompanion<DepartmentOverride> {
  final Value<String> locale;
  final Value<String> productKey;
  final Value<DepartmentId> departmentId;
  final Value<int> rowid;
  const DepartmentOverridesCompanion({
    this.locale = const Value.absent(),
    this.productKey = const Value.absent(),
    this.departmentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepartmentOverridesCompanion.insert({
    required String locale,
    required String productKey,
    required DepartmentId departmentId,
    this.rowid = const Value.absent(),
  }) : locale = Value(locale),
       productKey = Value(productKey),
       departmentId = Value(departmentId);
  static Insertable<DepartmentOverride> custom({
    Expression<String>? locale,
    Expression<String>? productKey,
    Expression<String>? departmentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (locale != null) 'locale': locale,
      if (productKey != null) 'product_key': productKey,
      if (departmentId != null) 'department_id': departmentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepartmentOverridesCompanion copyWith({
    Value<String>? locale,
    Value<String>? productKey,
    Value<DepartmentId>? departmentId,
    Value<int>? rowid,
  }) {
    return DepartmentOverridesCompanion(
      locale: locale ?? this.locale,
      productKey: productKey ?? this.productKey,
      departmentId: departmentId ?? this.departmentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (productKey.present) {
      map['product_key'] = Variable<String>(productKey.value);
    }
    if (departmentId.present) {
      map['department_id'] = Variable<String>(
        $DepartmentOverridesTable.$converterdepartmentId.toSql(
          departmentId.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepartmentOverridesCompanion(')
          ..write('locale: $locale, ')
          ..write('productKey: $productKey, ')
          ..write('departmentId: $departmentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OcrAliasesTable extends OcrAliases
    with TableInfo<$OcrAliasesTable, OcrAlias> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OcrAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctedNameMeta = const VerificationMeta(
    'correctedName',
  );
  @override
  late final GeneratedColumn<String> correctedName = GeneratedColumn<String>(
    'corrected_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [locale, sourceKey, correctedName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ocr_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<OcrAlias> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('corrected_name')) {
      context.handle(
        _correctedNameMeta,
        correctedName.isAcceptableOrUnknown(
          data['corrected_name']!,
          _correctedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctedNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locale, sourceKey};
  @override
  OcrAlias map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OcrAlias(
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      correctedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrected_name'],
      )!,
    );
  }

  @override
  $OcrAliasesTable createAlias(String alias) {
    return $OcrAliasesTable(attachedDatabase, alias);
  }
}

class OcrAlias extends DataClass implements Insertable<OcrAlias> {
  final String locale;
  final String sourceKey;
  final String correctedName;
  const OcrAlias({
    required this.locale,
    required this.sourceKey,
    required this.correctedName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['locale'] = Variable<String>(locale);
    map['source_key'] = Variable<String>(sourceKey);
    map['corrected_name'] = Variable<String>(correctedName);
    return map;
  }

  OcrAliasesCompanion toCompanion(bool nullToAbsent) {
    return OcrAliasesCompanion(
      locale: Value(locale),
      sourceKey: Value(sourceKey),
      correctedName: Value(correctedName),
    );
  }

  factory OcrAlias.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OcrAlias(
      locale: serializer.fromJson<String>(json['locale']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      correctedName: serializer.fromJson<String>(json['correctedName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locale': serializer.toJson<String>(locale),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'correctedName': serializer.toJson<String>(correctedName),
    };
  }

  OcrAlias copyWith({
    String? locale,
    String? sourceKey,
    String? correctedName,
  }) => OcrAlias(
    locale: locale ?? this.locale,
    sourceKey: sourceKey ?? this.sourceKey,
    correctedName: correctedName ?? this.correctedName,
  );
  OcrAlias copyWithCompanion(OcrAliasesCompanion data) {
    return OcrAlias(
      locale: data.locale.present ? data.locale.value : this.locale,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      correctedName: data.correctedName.present
          ? data.correctedName.value
          : this.correctedName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OcrAlias(')
          ..write('locale: $locale, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('correctedName: $correctedName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(locale, sourceKey, correctedName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OcrAlias &&
          other.locale == this.locale &&
          other.sourceKey == this.sourceKey &&
          other.correctedName == this.correctedName);
}

class OcrAliasesCompanion extends UpdateCompanion<OcrAlias> {
  final Value<String> locale;
  final Value<String> sourceKey;
  final Value<String> correctedName;
  final Value<int> rowid;
  const OcrAliasesCompanion({
    this.locale = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.correctedName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OcrAliasesCompanion.insert({
    required String locale,
    required String sourceKey,
    required String correctedName,
    this.rowid = const Value.absent(),
  }) : locale = Value(locale),
       sourceKey = Value(sourceKey),
       correctedName = Value(correctedName);
  static Insertable<OcrAlias> custom({
    Expression<String>? locale,
    Expression<String>? sourceKey,
    Expression<String>? correctedName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (locale != null) 'locale': locale,
      if (sourceKey != null) 'source_key': sourceKey,
      if (correctedName != null) 'corrected_name': correctedName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OcrAliasesCompanion copyWith({
    Value<String>? locale,
    Value<String>? sourceKey,
    Value<String>? correctedName,
    Value<int>? rowid,
  }) {
    return OcrAliasesCompanion(
      locale: locale ?? this.locale,
      sourceKey: sourceKey ?? this.sourceKey,
      correctedName: correctedName ?? this.correctedName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (correctedName.present) {
      map['corrected_name'] = Variable<String>(correctedName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OcrAliasesCompanion(')
          ..write('locale: $locale, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('correctedName: $correctedName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $DepartmentsTable departments = $DepartmentsTable(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $ShoppingItemsTable shoppingItems = $ShoppingItemsTable(this);
  late final $ShoppingStatesTable shoppingStates = $ShoppingStatesTable(this);
  late final $OcrImportStatesTable ocrImportStates = $OcrImportStatesTable(
    this,
  );
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $StoreAssociationsTable storeAssociations =
      $StoreAssociationsTable(this);
  late final $StoreObservationsTable storeObservations =
      $StoreObservationsTable(this);
  late final $DepartmentOverridesTable departmentOverrides =
      $DepartmentOverridesTable(this);
  late final $OcrAliasesTable ocrAliases = $OcrAliasesTable(this);
  late final Index shoppingItemsStore = Index(
    'shopping_items_store',
    'CREATE INDEX shopping_items_store ON shopping_items (store_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    departments,
    stores,
    shoppingItems,
    shoppingStates,
    ocrImportStates,
    preferences,
    storeAssociations,
    storeObservations,
    departmentOverrides,
    ocrAliases,
    shoppingItemsStore,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stores',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shopping_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stores',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('store_associations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stores',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('store_observations', kind: UpdateKind.update)],
    ),
  ]);
}
