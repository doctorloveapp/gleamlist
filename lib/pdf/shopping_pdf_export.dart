import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../persistence/app_database.dart';
import '../shopping/domain/department.dart';
import '../shopping/domain/shopping_list_projection.dart';
import '../shopping/presentation/shopping_labels.dart';
import 'shopping_pdf.dart';

Future<({String filename, Uint8List bytes})> exportShoppingPdf(
  ShoppingListProjection list,
  AppLocalizations strings, {
  required DateTime date,
  AssetBundle? assets,
}) async {
  final bundle = assets ?? rootBundle;
  final regular = await bundle.load('assets/fonts/Roboto-Regular.ttf');
  final medium = await bundle.load('assets/fonts/Roboto-Medium.ttf');
  final logo = await bundle.load('assets/logo_app.png');
  final stores = {for (final store in list.stores) store.id: store.name};
  final sections = <PdfSection>[];
  void addRow(List<ShoppingItem> items, int index, {required bool checked}) {
    final item = items[index];
    final row = (
      id: item.id,
      name: item.name,
      color: departmentColors[item.departmentId.index],
      startsBlock: list.startsBlock(items, index),
      checked: checked,
      details: [
        ?strings.quantityLabel(item),
        if (checked && stores[item.storeId] != null) stores[item.storeId]!,
      ],
    );
    sections.last.rows.add(row);
  }

  for (final (index, item) in list.active.indexed) {
    if (index == 0 || item.storeId != list.active[index - 1].storeId) {
      sections.add((title: stores[item.storeId], rows: []));
    }
    addRow(list.active, index, checked: false);
  }
  if (list.purchased.isNotEmpty) {
    sections.add((title: strings.purchased, rows: []));
    for (final index in list.purchased.asMap().keys) {
      addRow(list.purchased, index, checked: true);
    }
  }
  final bytes = await compute(renderShoppingPdf, (
    title: strings.appName,
    date: strings.shoppingPdfDate(date),
    emptyMessage: strings.shoppingEmpty,
    sections: sections,
    regular: regular,
    medium: medium,
    logo: Uint8List.sublistView(logo),
  ));
  return (
    filename: strings.shoppingPdfFile(
      strings.appName,
      DateFormat('yyyy-MM-dd', strings.localeName).format(date),
    ),
    bytes: bytes,
  );
}
