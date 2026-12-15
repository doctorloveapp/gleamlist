import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../classification/shopping_lexicon.dart';
import '../ocr/domain/ocr_geometry.dart';
import '../settings/domain/shopping_preferences.dart';
import 'app_database.dart';
import 'drift_shopping_repository.dart';

typedef _IncomingItem = ({ProductInput input, String key, String sourceKey});
typedef _MatchKey = ({String name, String? decimal, String? unit});

class DriftOcrRepository {
  DriftOcrRepository(this._db, this._shopping, this._lexicon);
  final AppDatabase _db;
  final DriftShoppingRepository _shopping;
  final Future<ShoppingLexicon> _lexicon;
  static const _locale = DriftShoppingRepository.locale;

  Stream<List<OcrAlias>> watchAliases() =>
      (_db.select(_db.ocrAliases)
            ..where((row) => row.locale.equals(_locale))
            ..orderBy([(row) => OrderingTerm.asc(row.sourceKey)]))
          .watch();

  Future<void> changeAlias(OcrAlias alias, String? correction) async {
    if (correction == null) {
      await (_db.delete(_db.ocrAliases)..where(
            (row) =>
                row.locale.equals(alias.locale) &
                row.sourceKey.equals(alias.sourceKey),
          ))
          .go();
    } else if (correction.trim().isNotEmpty) {
      await _db
          .into(_db.ocrAliases)
          .insertOnConflictUpdate(
            alias.copyWith(correctedName: correction.trim()),
          );
    }
  }

  Future<String?> pendingBatch() async => (await _state()).pendingBatch;

  Future<String> begin() async {
    final batch = const Uuid().v4();
    await _db
        .update(_db.ocrImportStates)
        .write(OcrImportStatesCompanion(pendingBatch: Value(batch)));
    return batch;
  }

  Future<void> cancel(String batch) =>
      (_db.update(_db.ocrImportStates)
            ..where((row) => row.pendingBatch.equals(batch)))
          .write(const OcrImportStatesCompanion(pendingBatch: Value(null)));

  Stream<List<ImportIssue>> watchIssues() => _db
      .select(_db.ocrImportStates)
      .watchSingle()
      .map(
        (row) => row.issues == null
            ? []
            : [
                for (final issue
                    in (jsonDecode(row.issues!) as List<Object?>)
                        .cast<Map<String, Object?>>())
                  (
                    screenshot: issue['screenshot'] as int,
                    kind: ImportIssueKind.values.byName(
                      issue['kind'] as String,
                    ),
                  ),
              ],
      );

  Future<ImportResult> commit(String batch, ImportPayload payload) async {
    final lexicon = await _lexicon;
    return _db.transaction(() async {
      if ((await _state()).pendingBatch != batch) {
        return (recognized: 0, added: 0, changed: false);
      }
      final incoming = await _prepare(payload.rows, lexicon);
      if (incoming.isEmpty) {
        await cancel(batch);
        return (recognized: 0, added: 0, changed: false);
      }
      final current = await (_db.select(
        _db.shoppingItems,
      )..orderBy([(row) => OrderingTerm.asc(row.insertionOrder)])).get();
      final mode =
          (await _db.select(_db.preferences).getSingle()).ocrImportMode;
      final replace = mode == OcrImportMode.replace;
      final toAdd = replace ? incoming : _unmatched(incoming, current);
      final partial = payload.issues.isNotEmpty;
      final changed = replace || toAdd.isNotEmpty;
      final priorDeletion =
          (await _db.select(_db.shoppingStates).getSingle()).deletedItem;
      if (replace) await _db.delete(_db.shoppingItems).go();
      for (final row in toAdd) {
        await _shopping.insertNewItem(row.input, ocrSourceKey: row.sourceKey);
      }
      if (partial || changed) {
        await _db
            .update(_db.shoppingStates)
            .write(const ShoppingStatesCompanion(deletedItem: Value(null)));
      }
      await _db
          .update(_db.ocrImportStates)
          .write(
            OcrImportStatesCompanion(
              pendingBatch: const Value(null),
              issues: partial
                  ? Value(
                      jsonEncode([
                        for (final issue in payload.issues)
                          {
                            'screenshot': issue.screenshot,
                            'kind': issue.kind.name,
                          },
                      ]),
                    )
                  : changed
                  ? const Value(null)
                  : const Value.absent(),
              snapshot: partial
                  ? Value(
                      jsonEncode({
                        'items': current.map((item) => item.toJson()).toList(),
                        'deletedItem': priorDeletion,
                      }),
                    )
                  : changed
                  ? const Value(null)
                  : const Value.absent(),
            ),
          );
      return (
        recognized: incoming.length,
        added: toAdd.length,
        changed: changed,
      );
    });
  }

  Future<void> undoImport() => _db.transaction(() async {
    final saved = (await _state()).snapshot;
    if (saved == null) return;
    final snapshot = jsonDecode(saved) as Map<String, Object?>;
    final rows = (snapshot['items'] as List<Object?>)
        .cast<Map<String, Object?>>();
    await _db.delete(_db.shoppingItems).go();
    await _db.batch(
      (batch) =>
          batch.insertAll(_db.shoppingItems, rows.map(ShoppingItem.fromJson)),
    );
    await _db
        .update(_db.shoppingStates)
        .write(
          ShoppingStatesCompanion(
            deletedItem: Value(snapshot['deletedItem'] as String?),
          ),
        );
    await _db.clearImportUndo();
  });

  Future<OcrImportState> _state() =>
      _db.select(_db.ocrImportStates).getSingle();

  Future<List<_IncomingItem>> _prepare(
    List<String> rows,
    ShoppingLexicon lexicon,
  ) async {
    final corrections = await (_db.select(
      _db.ocrAliases,
    )..where((row) => row.locale.equals(_locale))).get();
    final aliases = {
      for (final row in corrections) row.sourceKey: row.correctedName,
    };
    final incoming = <_IncomingItem>[];
    for (final row in rows) {
      final parsed = lexicon.parse(row);
      final sourceKey = productKey(parsed.name);
      final name = aliases[sourceKey] ?? parsed.name;
      final key = productKey(name);
      if (key.isEmpty) continue;
      incoming.add((
        input: (name: name, decimal: parsed.decimal, unit: parsed.unit),
        key: key,
        sourceKey: sourceKey,
      ));
    }
    return incoming;
  }
}

List<_IncomingItem> _unmatched(
  List<_IncomingItem> rows,
  List<ShoppingItem> existing,
) {
  final exact = <_MatchKey, List<String>>{};
  final byName = <String, List<String>>{};
  for (final item in existing.where((item) => item.checkedOrder == null)) {
    (exact[(
              name: item.normalizedName,
              decimal: item.quantityDecimal,
              unit: item.unitId,
            )] ??=
            [])
        .add(item.id);
    (byName[item.normalizedName] ??= []).add(item.id);
  }
  final consumed = <String>{};
  final matched = <int>{};
  for (final (position, row) in rows.indexed) {
    final candidates =
        exact[(
          name: row.key,
          decimal: row.input.decimal,
          unit: row.input.unit?.name,
        )] ??
        [];
    final id = candidates.where((id) => !consumed.contains(id)).firstOrNull;
    if (id != null && consumed.add(id)) matched.add(position);
  }
  // A screenshot often gives only the name. Keep a manually set amount in that case.
  for (final (position, row) in rows.indexed) {
    if (matched.contains(position) || row.input.decimal != null) continue;
    final id = (byName[row.key] ?? [])
        .where((id) => !consumed.contains(id))
        .firstOrNull;
    if (id != null && consumed.add(id)) matched.add(position);
  }
  return [
    for (final (position, row) in rows.indexed)
      if (!matched.contains(position)) row,
  ];
}
