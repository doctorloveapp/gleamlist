import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show compute;

import '../classification/shopping_lexicon.dart';
import '../settings_backup/settings_backup_codec.dart';
import 'app_database.dart';

class DriftSettingsBackupRepository {
  DriftSettingsBackupRepository(this._db);

  final AppDatabase _db;

  Future<Uint8List> exportBackup() async =>
      compute(encodeSettingsBackup, await _db.transaction(_snapshot));

  Future<void> restoreBackup(Uint8List bytes) async {
    final backup = await compute(decodeSettingsBackup, bytes);
    await _db.transaction(() => _restore(backup));
  }

  Future<SettingsBackup> _snapshot() async {
    final prefs = await _db.select(_db.preferences).getSingle();
    final departments = await (_db.select(
      _db.departments,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final stores = await (_db.select(
      _db.stores,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final associations =
        await (_db.select(_db.storeAssociations)..orderBy([
              (row) => OrderingTerm.asc(row.locale),
              (row) => OrderingTerm.asc(row.productKey),
            ]))
            .get();
    final observations = await (_db.select(
      _db.storeObservations,
    )..orderBy([(row) => OrderingTerm.asc(row.observationOrder)])).get();
    final overrides =
        await (_db.select(_db.departmentOverrides)..orderBy([
              (row) => OrderingTerm.asc(row.locale),
              (row) => OrderingTerm.asc(row.productKey),
            ]))
            .get();
    final aliases =
        await (_db.select(_db.ocrAliases)..orderBy([
              (row) => OrderingTerm.asc(row.locale),
              (row) => OrderingTerm.asc(row.sourceKey),
            ]))
            .get();
    final votes = <(String, String), List<BackupObservation>>{};
    for (final vote in observations) {
      (votes[(vote.locale, vote.productKey)] ??= []).add((
        token: vote.token,
        storeId: vote.storeId,
      ));
    }

    return (
      departmentOrder: departments.map((row) => row.id).toList(),
      stores: [
        for (final store in stores)
          (id: store.id, name: store.name, logo: store.logo),
      ],
      autoAssignStores: prefs.autoAssignStores,
      checkUpdatesOnStartup: prefs.checkUpdatesOnStartup,
      ocrImportMode: prefs.ocrImportMode,
      storeAssociations: [
        for (final row in associations)
          (
            locale: row.locale,
            productKey: row.productKey,
            pinnedStoreId: row.pinnedStoreId,
            observations: votes[(row.locale, row.productKey)] ?? [],
          ),
      ],
      departmentOverrides: [
        for (final row in overrides)
          (
            locale: row.locale,
            productKey: row.productKey,
            departmentId: row.departmentId,
          ),
      ],
      ocrAliases: [
        for (final row in aliases)
          (
            locale: row.locale,
            sourceKey: row.sourceKey,
            correctedName: row.correctedName,
          ),
      ],
    );
  }

  Future<void> _restore(SettingsBackup backup) async {
    await _db.delete(_db.storeObservations).go();
    await _db.delete(_db.storeAssociations).go();
    await _reconcileStores(backup.stores);

    await _db.customUpdate(
      'UPDATE departments SET position = -position - 1',
      updates: {_db.departments},
    );
    await _db.batch((batch) {
      for (final (position, id) in backup.departmentOrder.indexed) {
        batch.update(
          _db.departments,
          DepartmentsCompanion(position: Value(position)),
          where: (row) => row.id.equals(id.name),
        );
      }
    });
    await _db
        .update(_db.preferences)
        .write(
          PreferencesCompanion(
            ocrImportMode: Value(backup.ocrImportMode),
            autoAssignStores: Value(backup.autoAssignStores),
            checkUpdatesOnStartup: Value(backup.checkUpdatesOnStartup),
          ),
        );

    final state = await _db.select(_db.shoppingStates).getSingle();
    var sequence = state.sequence;
    await _db.batch((batch) {
      for (final association in backup.storeAssociations) {
        batch.insert(
          _db.storeAssociations,
          StoreAssociationsCompanion.insert(
            locale: association.locale,
            productKey: association.productKey,
            pinnedStoreId: Value(association.pinnedStoreId),
          ),
        );
        for (final vote in association.observations) {
          batch.insert(
            _db.storeObservations,
            StoreObservationsCompanion.insert(
              token: vote.token,
              locale: association.locale,
              productKey: association.productKey,
              storeId: Value(vote.storeId),
              observationOrder: ++sequence,
            ),
          );
        }
      }
    });
    if (sequence != state.sequence) {
      await _db
          .update(_db.shoppingStates)
          .write(ShoppingStatesCompanion(sequence: Value(sequence)));
    }
    await _db.delete(_db.departmentOverrides).go();
    await _db.delete(_db.ocrAliases).go();
    await _db.batch((batch) {
      batch.insertAll(_db.departmentOverrides, [
        for (final row in backup.departmentOverrides)
          DepartmentOverride(
            locale: row.locale,
            productKey: row.productKey,
            departmentId: row.departmentId,
          ),
      ]);
      batch.insertAll(_db.ocrAliases, [
        for (final row in backup.ocrAliases)
          OcrAlias(
            locale: row.locale,
            sourceKey: row.sourceKey,
            correctedName: row.correctedName,
          ),
      ]);
    });
  }

  Future<void> _reconcileStores(List<BackupStore> incoming) async {
    final current = await _db.select(_db.stores).get();
    final ids = incoming.map((store) => store.id).toSet();
    final removed = current
        .map((store) => store.id)
        .where((id) => !ids.contains(id))
        .toSet();
    if (removed.isNotEmpty) {
      var changedList = false;
      for (final id in removed) {
        final affected =
            await (_db.update(_db.shoppingItems)
                  ..where((row) => row.storeId.equals(id)))
                .write(const ShoppingItemsCompanion(storeId: Value(null)));
        changedList = changedList || affected > 0;
        await (_db.delete(_db.stores)..where((row) => row.id.equals(id))).go();
      }
      if (changedList || await _undoReferences(removed)) {
        await _db.clearImportUndo();
      }
    }

    // Free both unique indexes before upserting, including when two names swap.
    final names = [
      ...current.map((store) => store.normalizedName),
      ...incoming.map((store) => productKey(store.name)),
    ];
    var prefix = '_restore_';
    while (names.any((name) => name.startsWith(prefix))) {
      prefix = '_$prefix';
    }
    await _db.customUpdate(
      'UPDATE stores SET position = -position - 1, normalized_name = ? || id',
      variables: [Variable(prefix)],
      updates: {_db.stores},
    );
    await _db.batch((batch) {
      for (final (position, store) in incoming.indexed) {
        batch.insert(
          _db.stores,
          Store(
            id: store.id,
            position: position,
            name: store.name,
            normalizedName: productKey(store.name),
            logo: store.logo,
          ),
          onConflict: DoUpdate(
            (_) => StoresCompanion(
              position: Value(position),
              name: Value(store.name),
              normalizedName: Value(productKey(store.name)),
              logo: Value(store.logo),
            ),
          ),
        );
      }
    });
  }

  Future<bool> _undoReferences(Set<String> removed) async {
    final saved = (await _db.select(_db.ocrImportStates).getSingle()).snapshot;
    if (saved == null) return false;
    final snapshot = jsonDecode(saved) as Map<String, Object?>;
    final items = (snapshot['items'] as List<Object?>)
        .cast<Map<String, Object?>>();
    if (items.any((row) => removed.contains(row['storeId']))) return true;
    final deleted = snapshot['deletedItem'] as String?;
    return deleted != null &&
        removed.contains(
          (jsonDecode(deleted) as Map<String, Object?>)['storeId'],
        );
  }
}
