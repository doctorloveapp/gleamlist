import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../classification/shopping_lexicon.dart';
import '../ocr/domain/ocr_geometry.dart';
import '../settings/domain/shopping_preferences.dart';
import 'app_database.dart';
import 'drift_shopping_repository.dart';
import 'product_duplicates.dart';

typedef _IncomingItem = ({ProductInput input, String sourceKey});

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
      final partial = payload.issues.isNotEmpty;
      final priorDeletion =
          (await _db.select(_db.shoppingStates).getSingle()).deletedItem;
      final retained = replace ? <String>{} : null;
      var added = 0;
      var changed = false;
      // Specific amounts claim their rows before any incomplete entries.
      final ordered = incoming.indexed.toList()
        ..sort((a, b) {
          final byCompleteness = _completeness(
            b.$2.input,
          ).compareTo(_completeness(a.$2.input));
          return byCompleteness == 0 ? a.$1.compareTo(b.$1) : byCompleteness;
        });
      for (final (_, row) in ordered) {
        final result = await _shopping.reconcileProduct(
          row.input,
          ocrSourceKey: row.sourceKey,
          retained: retained,
        );
        if (result == ProductWrite.added) added++;
        if (result != ProductWrite.unchanged) changed = true;
      }
      if (retained != null) {
        final obsolete = current.where(
          (row) => row.checkedOrder == null && !retained.contains(row.id),
        );
        if (obsolete.isNotEmpty) {
          final deleted =
              await (_db.delete(_db.shoppingItems)..where(
                    (row) =>
                        row.checkedOrder.isNull() &
                        row.id.isIn(obsolete.map((item) => item.id)),
                  ))
                  .go();
          changed = changed || deleted > 0;
        }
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
      return (recognized: incoming.length, added: added, changed: changed);
    });
  }

  Future<void> undoImport() => _db.transaction(() async {
    final saved = (await _state()).snapshot;
    if (saved == null) return;
    final snapshot = jsonDecode(saved) as Map<String, Object?>;
    final current = {
      for (final item in await _db.select(_db.shoppingItems).get())
        item.id: item,
    };
    final rows = (snapshot['items'] as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((json) {
          final item = ShoppingItem.fromJson(json);
          final live = current[item.id];
          if (live == null || live.checkedOrder != item.checkedOrder) {
            return item;
          }
          return item.copyWith(
            legacyPurchaseTrackedFrom: Value(
              live.legacyPurchaseTrackedFrom ?? item.legacyPurchaseTrackedFrom,
            ),
            archivedAt: Value(live.archivedAt ?? item.archivedAt),
          );
        })
        .toList();
    await _db.delete(_db.shoppingItems).go();
    await _db.batch((batch) => batch.insertAll(_db.shoppingItems, rows));
    await ProductDuplicates(_db).repairAll();
    await _shopping.refreshPurchaseHistory();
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
        sourceKey: sourceKey,
      ));
    }
    return incoming;
  }
}

int _completeness(ProductInput input) =>
    (input.decimal == null ? 0 : 1) + (input.unit == null ? 0 : 1);
