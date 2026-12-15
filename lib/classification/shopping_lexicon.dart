import 'dart:convert';

import 'package:unorm_dart/unorm_dart.dart' as unicode;

import '../shopping/domain/department.dart';

enum ShoppingUnit { g, kg, ml, l, pieces, packs }

typedef ProductInput = ({String name, String? decimal, ShoppingUnit? unit});

String productKey(String text) => unicode
    .nfc(text)
    .toLowerCase()
    .replaceAll('’', "'")
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

String alphabeticalKey(String text) =>
    unicode.nfd(text).replaceAll(RegExp(r'\p{M}', unicode: true), '');

class ShoppingLexicon {
  ShoppingLexicon.fromJson(String source)
    : this._(jsonDecode(source) as Map<String, Object?>);

  ShoppingLexicon._(Map<String, Object?> data)
    : _units = _readGroups(data['units'], ShoppingUnit.values),
      _qualifiers = _readGroups(data['qualifiers'], DepartmentId.values),
      _departments = _readGroups(data['departments'], DepartmentId.values);

  final Map<ShoppingUnit, List<String>> _units;
  final Map<DepartmentId, List<String>> _qualifiers;
  final Map<DepartmentId, List<String>> _departments;

  static Map<T, List<String>> _readGroups<T extends Enum>(
    Object? raw,
    List<T> ids,
  ) {
    final map = raw as Map<String, Object?>;
    return {
      for (final id in ids)
        if (map[id.name] case final List<Object?> words)
          id: words.cast<String>(),
    };
  }

  DepartmentId classify(String key) {
    final folded = alphabeticalKey(key);
    final words = folded.split(RegExp(r"[^\p{L}\p{N}]+", unicode: true));
    final phrase = ' ${words.where((word) => word.isNotEmpty).join(' ')} ';
    for (final entry in _qualifiers.entries) {
      if (entry.value.any((word) => phrase.contains(' $word '))) {
        return entry.key;
      }
    }
    var bestScore = 0;
    var best = DepartmentId.other;
    final winners = <DepartmentId>{};
    for (final entry in _departments.entries) {
      for (final term in entry.value) {
        final match = alphabeticalKey(term);
        if (!phrase.contains(' $match ')) continue;
        final score = term.split(' ').length * 2 + (match == folded ? 1 : 0);
        if (score > bestScore) {
          bestScore = score;
          best = entry.key;
          winners.clear();
        }
        if (score == bestScore) winners.add(entry.key);
      }
    }
    return winners.length == 1 ? best : DepartmentId.other;
  }

  ProductInput parse(String raw) {
    final text = raw.trim();
    final fallback = (name: text, decimal: null, unit: null);
    final match = RegExp(r'^([0-9]+(?:[.,][0-9]+)?)\s+(.+)$').firstMatch(text);
    if (match == null) return fallback;
    final decimal = quantityDecimal(match[1]!);
    final tail = match[2]!;
    if (decimal == null ||
        RegExp(
          r'^(?:in\s+\d|\d|[x×/]\s*\d|[.,])',
          caseSensitive: false,
        ).hasMatch(tail)) {
      return fallback;
    }
    final unitName = tail.split(RegExp(r'\s+')).first.toLowerCase();
    for (final entry in _units.entries) {
      if (!entry.value.contains(unitName)) continue;
      final name = tail
          .substring(unitName.length)
          .trimLeft()
          .replaceFirst(RegExp(r'^di\s+', caseSensitive: false), '');
      return name.isEmpty
          ? fallback
          : (name: name, decimal: decimal, unit: entry.key);
    }
    return (name: tail, decimal: decimal, unit: null);
  }
}

String? quantityDecimal(String raw) {
  final value = raw.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(?:\.\d+)?$').hasMatch(value) ||
      !RegExp(r'[1-9]').hasMatch(value)) {
    return null;
  }
  final parts = value.split('.');
  final integer = parts.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final fraction = parts.length == 1
      ? ''
      : parts.last.replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? integer : '$integer.$fraction';
}
