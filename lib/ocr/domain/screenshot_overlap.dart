import '../../classification/shopping_lexicon.dart';

typedef SequenceKey = ({String name, String? decimal, ShoppingUnit? unit});

List<String> mergeScreenshotRows(
  List<List<String?>> screenshots,
  ShoppingLexicon lexicon,
) {
  final keys = screenshots
      .map(
        (rows) => rows.map((row) {
          if (row == null) return null;
          final input = lexicon.parse(row);
          return (
            name: productKey(input.name),
            decimal: input.decimal,
            unit: input.unit,
          );
        }).toList(),
      )
      .toList();
  final edges = <({int from, int to, int length})>[
    for (var from = 0; from < keys.length; from++)
      for (var to = 0; to < keys.length; to++)
        if (from != to)
          if (_overlap(keys[from], keys[to]) case final length when length > 0)
            (from: from, to: to, length: length),
  ];
  final next = <int, ({int from, int to, int length})>{
    for (final edge in edges)
      if (!edges.any(
        (other) =>
            other != edge &&
            other.length >= edge.length &&
            (other.from == edge.from || other.to == edge.to),
      ))
        edge.from: edge,
  };
  final predecessors = next.values.map((edge) => edge.to).toSet();
  final visited = <int>{};
  final groups = <({int order, List<String?> rows})>[];
  for (var index = 0; index < screenshots.length; index++) {
    if (predecessors.contains(index)) continue;
    final rows = screenshots[index].toList();
    var current = index;
    var order = index;
    while (visited.add(current) && next[current] != null) {
      final edge = next[current]!;
      final appended = screenshots[edge.to];
      final offset = rows.length - edge.length;
      for (var slot = 0; slot < edge.length; slot++) {
        rows[offset + slot] ??= appended[slot];
      }
      rows.addAll(appended.skip(edge.length));
      current = edge.to;
      if (current < order) order = current;
    }
    groups.add((order: order, rows: rows));
  }
  // A cycle has no reliable starting point. Keep each occurrence.
  for (var index = 0; index < screenshots.length; index++) {
    if (!visited.contains(index)) {
      groups.add((order: index, rows: screenshots[index]));
    }
  }
  groups.sort((a, b) => a.order.compareTo(b.order));
  return groups.expand((group) => group.rows).whereType<String>().toList();
}

int _overlap(List<SequenceKey?> first, List<SequenceKey?> second) {
  var size = first.length < second.length ? first.length : second.length;
  for (; size >= 2; size--) {
    final anchors = <SequenceKey>{};
    var conflict = false;
    for (var index = 0; index < size; index++) {
      final a = first[first.length - size + index], b = second[index];
      if (a == null || b == null) continue;
      if (a != b) {
        conflict = true;
        break;
      }
      anchors.add(a);
    }
    if (!conflict && anchors.map((anchor) => anchor.name).toSet().length >= 2) {
      return size;
    }
  }
  return 0;
}
