import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/l10n/generated/app_localizations_it.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/tables/shopping_tables.dart';
import 'package:gleamlist/pdf/shopping_pdf_export.dart';
import 'package:gleamlist/shopping/domain/shopping_list_projection.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final date = DateTime(2026, 12, 14, 21, 33);
  final strings = AppLocalizationsIt();
  final departments = [
    for (final (position, id) in DepartmentId.values.reversed.indexed)
      Department(id: id, position: position),
  ];

  setUpAll(() => initializeDateFormatting('it'));

  test(
    'exports a multipage snapshot with duplicate products and checks',
    () async {
      final list = ShoppingListProjection(
        [
          _item(3, 'Mozzarelle', store: 'coop'),
          _item(1, 'Pere', department: DepartmentId.produce),
          _item(2, 'Caffè', quantity: '0.5'),
          _item(4, 'Mozzarelle', store: 'coop'),
          for (var index = 5; index <= 25; index++)
            _item(
              index,
              'Pasta ${index.toString().padLeft(2, '0')}',
              store: 'coop',
            ),
          _item(
            26,
            'Crackers integrali con semi di sesamo e con indicazioni '
            'di confezionamento per tutta la settimana',
            store: 'lidl',
          ),
          _item(27, 'Latte', store: 'lidl', purchased: 31),
          _item(28, 'Tè verde', store: 'coop', purchased: 32),
        ],
        departments,
        false,
        stores: const [
          Store(id: 'lidl', name: 'Lidl', normalizedName: 'lidl', position: 1),
          Store(id: 'coop', name: 'Coop', normalizedName: 'coop', position: 0),
        ],
      );
      expect(list.active.take(4).map((row) => row.id), [
        _uuid(2),
        _uuid(1),
        _uuid(3),
        _uuid(4),
      ]);
      final pdf = await exportShoppingPdf(list, strings, date: date);
      expect(pdf.filename, 'Gleamlist-2026-12-14.pdf');
      final output = Directory('build/phase5');
      await output.create(recursive: true);
      await File('${output.path}/sample.pdf').writeAsBytes(pdf.bytes);
      await File('${output.path}/expected.json').writeAsString(
        jsonEncode([
          for (final row in [...list.active, ...list.purchased])
            {
              'name': row.name,
              'id': row.id,
              'checked': row.checkedOrder != null,
            },
        ]),
      );
    },
  );

  test('exports one page for an empty list and keeps oversized rows', () async {
    final empty = ShoppingListProjection([], departments, false);
    final long = ShoppingListProjection(
      [_item(1, List.filled(165, 'Indicazione molto lunga').join(' '))],
      departments,
      false,
    );
    for (final (name, list) in [('empty', empty), ('long', long)]) {
      final pdf = await exportShoppingPdf(list, strings, date: date);
      final target = File('build/phase5/$name.pdf');
      await target.parent.create(recursive: true);
      await target.writeAsBytes(pdf.bytes);
    }
  });
}

String _uuid(int id) =>
    '00000000-0000-4000-8000-${id.toString().padLeft(12, '0')}';

ShoppingItem _item(
  int id,
  String name, {
  String? store,
  String? quantity,
  int? purchased,
  DepartmentId department = DepartmentId.pantry,
}) => ShoppingItem(
  id: _uuid(id),
  name: name,
  normalizedName: name.toLowerCase(),
  locale: 'it',
  departmentId: department,
  storeId: store,
  quantityDecimal: quantity,
  unitId: quantity == null ? null : 'kg',
  insertionOrder: id,
  checkedOrder: purchased,
  source: ShoppingItemSource.manual,
);
