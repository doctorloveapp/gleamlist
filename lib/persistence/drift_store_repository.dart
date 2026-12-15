import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../classification/shopping_lexicon.dart';
import 'app_database.dart';
import 'tables/shopping_tables.dart';
import 'drift_store_learning.dart';

class DuplicateStoreName implements Exception {
  const DuplicateStoreName();
}

class DriftStoreRepository {
  DriftStoreRepository(this._db) : learning = DriftStoreLearning(_db);
  final AppDatabase _db;
  final DriftStoreLearning learning;

  SimpleSelectStatement<Stores, Store> _ordered() =>
      _db.select(_db.stores)
        ..orderBy([(row) => OrderingTerm.asc(row.position)]);

  Future<List<Store>> read() => _ordered().get();
  Stream<List<Store>> watch() => _ordered().watch();

  Future<void> save(
    String name,
    Uint8List? logo, {
    String? id,
  }) => _db.transaction(() async {
    final trimmed = name.trim();
    final normalized = productKey(trimmed);
    if (normalized.isEmpty) throw ArgumentError.value(name);
    final duplicate = await (_db.select(
      _db.stores,
    )..where((row) => row.normalizedName.equals(normalized))).getSingleOrNull();
    if (duplicate != null && duplicate.id != id) {
      throw const DuplicateStoreName();
    }
    if (id == null) {
      final ordered = await read();
      await _db
          .into(_db.stores)
          .insert(
            StoresCompanion.insert(
              id: const Uuid().v4(),
              name: trimmed,
              normalizedName: normalized,
              logo: Value(logo),
              position: ordered.isEmpty ? 0 : ordered.last.position + 1,
            ),
          );
    } else {
      await (_db.update(_db.stores)..where((row) => row.id.equals(id))).write(
        StoresCompanion(
          name: Value(trimmed),
          normalizedName: Value(normalized),
          logo: Value(logo),
        ),
      );
    }
  });

  Future<void> remove(String id) => _db.transaction(() async {
    // Foreign keys preserve shopping rows and turn votes for the removed store into abstentions.
    final removed = await (_db.delete(
      _db.stores,
    )..where((row) => row.id.equals(id))).go();
    if (removed > 0) await _db.clearImportUndo();
    await learning.discardEmpty();
  });

  Future<void> move(String id, int position) => _db.transaction(() async {
    final ordered = await read();
    final index = ordered.indexWhere((row) => row.id == id);
    if (index < 0 ||
        index == position ||
        position < 0 ||
        position >= ordered.length) {
      return;
    }
    ordered.insert(position, ordered.removeAt(index));
    await _db.customUpdate(
      'UPDATE stores SET position = -position - 1',
      updates: {_db.stores},
      updateKind: UpdateKind.update,
    );
    await _db.batch((batch) {
      for (final (rank, row) in ordered.indexed) {
        batch.update(
          _db.stores,
          StoresCompanion(position: Value(rank)),
          where: (store) => store.id.equals(row.id),
        );
      }
    });
  });
}
