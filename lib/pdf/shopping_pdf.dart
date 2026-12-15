import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as image;
import 'package:pdf/pdf.dart';
import 'package:unorm_dart/unorm_dart.dart' as unicode;

typedef PdfRow = ({
  String id,
  String name,
  List<String> details,
  int color,
  bool checked,
  bool startsBlock,
});
typedef PdfSection = ({String? title, List<PdfRow> rows});
typedef ShoppingPdf = ({
  String title,
  String date,
  String emptyMessage,
  List<PdfSection> sections,
  ByteData regular,
  ByteData medium,
  Uint8List logo,
});

Future<Uint8List> renderShoppingPdf(ShoppingPdf input) async {
  final writer = _ShoppingPdfWriter(input);
  writer.newPage(first: true);
  if (input.sections.isEmpty) {
    writer.text(input.emptyMessage, 11, _margin, writer.y - 14);
  }
  for (final section in input.sections) {
    writer.section(section);
  }
  return writer.document.save();
}

const _format = PdfPageFormat.a5;
const _margin = 30.0;
final _width = _format.width - _margin * 2;
const _checkboxWidth = 62.0;
const _rowTextX = _margin + _checkboxWidth + 3;
const _blockGap = 5.0;
const _lineHeight = 15.0;
const _rowPadding = 7.0;
const _minimumRowHeight = 40.0;
const _ink = PdfColor.fromInt(0xff172238);
const _muted = PdfColor.fromInt(0xff465369);
const _accent = PdfColor.fromInt(0xff12598c);

class _ShoppingPdfWriter {
  _ShoppingPdfWriter(this.input) {
    regular = PdfTtfFont(document, input.regular);
    medium = PdfTtfFont(document, input.medium);
    final decoded = image.decodePng(input.logo);
    if (decoded == null) throw const FormatException('PDF logo');
    logo = PdfImage.fromImage(
      document,
      image: image.copyResize(decoded, width: 144),
    );
  }

  final ShoppingPdf input;
  final document = PdfDocument();
  late final PdfFont regular;
  late final PdfFont medium;
  late final PdfImage logo;
  late PdfPage page;
  late PdfGraphics graphics;
  late double y;

  void newPage({bool first = false}) {
    page = PdfPage(document, pageFormat: _format);
    graphics = page.getGraphics();
    y = _format.height - _margin;
    if (first) {
      final scale = 38 / math.max(logo.width, logo.height);
      graphics.drawImage(
        logo,
        _margin,
        y - logo.height * scale,
        logo.width * scale,
        logo.height * scale,
      );
      text(input.title, 22, _margin + 49, y - 19, emphasis: true);
      text(input.date, 11, _margin + 49, y - 36, color: _muted);
      y -= 49;
    } else {
      text(input.title, 11, _margin, y - 10, emphasis: true);
      y -= 17;
    }
    graphics
      ..setStrokeColor(_accent)
      ..setLineWidth(.7)
      ..moveTo(_margin, y)
      ..lineTo(_margin + _width, y)
      ..strokePath();
    y -= 10;
  }

  void section(PdfSection section) {
    final titleLines = section.title == null
        ? <String>[]
        : wrap(section.title!, 13, _width - 16, medium);
    final heading = titleLines.length <= 8
        ? titleLines
        : [...titleLines.take(7), '${titleLines[7]}…'];
    // At least the first line of even an unusually long product fits.
    final headingHeight = heading.isEmpty ? 0.0 : heading.length * 16 + 12.0;
    final rows = [
      for (final row in section.rows)
        (
          row: row,
          lines: [
            for (final line in wrap(row.name, 12, _width - 74, regular))
              (text: line, detail: false),
            for (final detail in row.details)
              for (final line in wrap(detail, 10.5, _width - 74, regular))
                (text: line, detail: true),
          ],
        ),
    ];
    var pendingHeading = heading.isNotEmpty;
    for (var index = 0; index < rows.length; index++) {
      final (:row, :lines) = rows[index];
      var end = index + 1;
      if (row.startsBlock) {
        while (end < rows.length && !rows[end].row.startsBlock) {
          end++;
        }
      }
      final blockHeight = rows
          .getRange(index, end)
          .fold(0.0, (sum, entry) => sum + rowHeight(entry.lines.length));
      final before = pendingHeading ? headingHeight : 0.0;
      final gap = row.startsBlock ? _blockGap : 0.0;
      final room = y - _margin;
      final freshCapacity = _format.height - _margin * 2 - 27 - headingHeight;
      final firstRowHeight = rowHeight(lines.length);
      if (room < before + gap + math.min(firstRowHeight, _minimumRowHeight) ||
          (blockHeight + gap <= freshCapacity &&
              room < before + gap + blockHeight) ||
          (firstRowHeight + gap <= freshCapacity &&
              room < before + gap + firstRowHeight)) {
        newPage();
        pendingHeading = heading.isNotEmpty;
      }
      if (pendingHeading) drawHeading(heading, headingHeight);
      pendingHeading = false;
      y -= gap;
      var start = 0;
      do {
        final available = ((y - _margin - _rowPadding * 2) / _lineHeight)
            .floor();
        final stop = math.min(lines.length, start + available);
        drawRow(row, lines.sublist(start, stop), first: start == 0);
        start = stop;
        if (start < lines.length) {
          newPage();
          if (heading.isNotEmpty) drawHeading(heading, headingHeight);
        }
      } while (start < lines.length);
    }
  }

  void drawHeading(List<String> lines, double height) {
    graphics
      ..setFillColor(PdfColor.fromInt(0xffedf2f7))
      ..drawRect(_margin, y - height, _width, height - 4)
      ..fillPath();
    for (final (index, line) in lines.indexed) {
      text(line, 13, _margin + 8, y - 19 - index * 16, emphasis: true);
    }
    y -= height;
  }

  double rowHeight(int lines) =>
      math.max(_minimumRowHeight, lines * _lineHeight + _rowPadding * 2);

  void drawRow(
    PdfRow row,
    List<({String text, bool detail})> lines, {
    required bool first,
  }) {
    final height = rowHeight(lines.length);
    final bottom = y - height;
    graphics
      ..setFillColor(PdfColor.fromInt(row.color))
      ..drawRect(_margin, bottom, _width, height)
      ..fillPath();
    if (first) {
      final state = row.checked ? '/Yes' : '/Off';
      final field = PdfButtonField(
        fieldName: 'item_${row.id}',
        alternateName: row.name,
        rect: PdfRect(_margin, y - _minimumRowHeight, _checkboxWidth, 40),
        value: state,
        defaultValue: state,
      );
      for (final value in ['/Off', '/Yes']) {
        final appearance = field.appearance(
          document,
          PdfAnnotAppearance.normal,
          name: value,
          selected: value == state,
        );
        appearance
          ..setStrokeColor(_accent)
          ..setLineWidth(1.3)
          ..drawRect(23, 12, 16, 16)
          ..strokePath();
        if (value == '/Yes') {
          appearance
            ..setLineWidth(2)
            ..moveTo(26, 20)
            ..lineTo(30, 16)
            ..lineTo(37, 25)
            ..strokePath();
        }
      }
      PdfAnnot(page, field);
    }
    final firstBaseline = lines.length == 1 ? y - 24 : y - 17;
    for (final (index, line) in lines.indexed) {
      text(
        line.text,
        line.detail ? 10.5 : 12,
        _rowTextX,
        firstBaseline - index * _lineHeight,
        color: line.detail ? _muted : _ink,
      );
    }
    y = bottom;
  }

  void text(
    String value,
    double size,
    double x,
    double baseline, {
    bool emphasis = false,
    PdfColor color = _ink,
  }) {
    graphics
      ..setFillColor(color)
      ..drawString(emphasis ? medium : regular, size, value, x, baseline);
  }
}

List<String> wrap(String value, double size, double width, PdfFont font) {
  final lines = <String>[];
  var current = '';
  double measure(String text) => font.stringMetrics(text).advanceWidth * size;
  for (final word in unicode.nfc(value).trim().split(RegExp(r'\s+'))) {
    final visible = String.fromCharCodes(
      word.runes.map((rune) => font.isRuneSupported(rune) ? rune : 0x25a1),
    );
    final combined = current.isEmpty ? visible : '$current $visible';
    if (measure(combined) <= width) {
      current = combined;
      continue;
    }
    if (current.isNotEmpty) lines.add(current);
    current = '';
    for (final rune in visible.runes) {
      final character = String.fromCharCode(rune);
      if (current.isNotEmpty && measure(current + character) > width) {
        lines.add(current);
        current = '';
      }
      current += character;
    }
  }
  return [...lines, if (current.isNotEmpty) current];
}
