import 'dart:math' as math;

import 'ocr_geometry.dart';

final _letter = RegExp(r'\p{L}', unicode: true);
final _bullet = RegExp(r'^(?:[•●▪◦‣*–—-]|\d{1,2}[.)])\s+');
final _clock = RegExp(r'(?:^|\s)(?:[01]?\d|2[0-3]):[0-5]\d(?:\s*[✓✔]+)?$');

List<String> readPlainListRows(List<OcrLine> lines) {
  final clocks = <OcrBox>[];
  final candidates = <({String name, OcrBox box, bool hasTime})>[];
  for (final line in lines) {
    if (line.confidence < 60 || boxHeight(line.box) <= 0) continue;
    final text = line.text.trim();
    final clock = _clock.firstMatch(text);
    final name = (clock == null ? text : text.substring(0, clock.start))
        .trim()
        .replaceFirst(_bullet, '');
    if (_letter.hasMatch(name)) {
      candidates.add((name: name, box: line.box, hasTime: clock != null));
    } else if (clock != null && name.isEmpty) {
      clocks.add(line.box);
    }
  }
  candidates.sort((a, b) {
    final vertical = a.box.top.compareTo(b.box.top);
    return vertical != 0 ? vertical : a.box.left.compareTo(b.box.left);
  });

  // A list is a continuous column of similarly sized lines. A lone line
  // needs a nearby chat timestamp to distinguish it from screen headings.
  final blocks = <List<({String name, OcrBox box, bool hasTime})>>[];
  for (final candidate in candidates) {
    if (blocks.isEmpty || !_continues(blocks.last.last.box, candidate.box)) {
      blocks.add([]);
    }
    blocks.last.add(candidate);
  }
  final lists =
      blocks
          .where(
            (block) =>
                block.length > 1 ||
                block.single.hasTime ||
                clocks.any((clock) => _isMessageTime(block.single.box, clock)),
          )
          .toList()
        ..sort((a, b) => b.length.compareTo(a.length));
  if (lists.isEmpty ||
      (lists.length > 1 && lists[0].length == lists[1].length)) {
    return [];
  }
  return [for (final row in lists.first) row.name];
}

bool _continues(OcrBox previous, OcrBox next) {
  final small = math.min(boxHeight(previous), boxHeight(next));
  final large = math.max(boxHeight(previous), boxHeight(next));
  final gap = centerY(next) - centerY(previous);
  return (previous.left - next.left).abs() <= large * .8 &&
      small >= large * .65 &&
      gap >= small * .65 &&
      gap <= large * 2.4;
}

bool _isMessageTime(OcrBox row, OcrBox clock) =>
    clock.left >= row.right &&
    centerY(clock) >= centerY(row) - boxHeight(row) * .3 &&
    centerY(clock) <= row.bottom + boxHeight(row);
