import 'dart:io';

import 'package:pdf/pdf.dart';

void main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run bin/generate.dart <output.pdf>');
    exitCode = 64;
    return;
  }

  final document = PdfDocument();
  final font = PdfFont.helvetica(document);
  final firstPage = PdfPage(document, pageFormat: PdfPageFormat.a5);
  final secondPage = PdfPage(document, pageFormat: PdfPageFormat.a5);

  addRow(firstPage, font, 470, 'Latte', 1, checked: false);
  addRow(firstPage, font, 414, 'Latte', 2, checked: true);
  addRow(secondPage, font, 470, 'Pasta', 3, checked: false);

  final output = File(args.single);
  await output.parent.create(recursive: true);
  await output.writeAsBytes(await document.save());
  stdout.writeln(output.path);
}

void addRow(
  PdfPage page,
  PdfFont font,
  double y,
  String product,
  int fixtureId, {
  required bool checked,
}) {
  final field = PdfButtonField(
    fieldName: 'item_00000000-0000-4000-8000-00000000000$fixtureId',
    alternateName: product,
    rect: PdfRect(30, y, 62, 40),
    value: checked ? '/Yes' : '/Off',
    defaultValue: checked ? '/Yes' : '/Off',
  );

  drawAppearance(page.pdfDocument, field, '/Off', selected: !checked);
  drawAppearance(page.pdfDocument, field, '/Yes', selected: checked);
  PdfAnnot(page, field);

  page.getGraphics().drawString(font, 15, product, 101, y + 15);
}

void drawAppearance(
  PdfDocument document,
  PdfButtonField field,
  String state, {
  required bool selected,
}) {
  final appearance = field.appearance(
    document,
    PdfAnnotAppearance.normal,
    name: state,
    selected: selected,
  );

  appearance
    ..setStrokeColor(PdfColors.blue900)
    ..setLineWidth(1.5)
    ..drawRect(23, 12, 16, 16)
    ..strokePath();
  if (state == '/Yes') {
    appearance
      ..setLineWidth(2)
      ..moveTo(26, 20)
      ..lineTo(30, 16)
      ..lineTo(37, 25)
      ..strokePath();
  }
}
