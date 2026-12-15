import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../shopping/domain/store_learning.dart';
import 'app_database.dart';
import 'tables/settings_tables.dart';

typedef LearnedAssociation = ({
  String key,
  String locale,
  String? pinned,
  String? suggested,
  int votes,
  int supportingVotes,
});

class DriftStoreLearning {
  DriftStoreLearning(this._db);
  final AppDatabase _db;

  Future<String?> automaticStore(String locale, String key) async {
    final enabled =
        (await _db.select(_db.preferences).getSingle()).autoAssignStores;
    if (!enabled) return null;
    final association = await _association(locale, key).getSingleOrNull();
    return association == null ? null : (await _summary(association)).suggested;
  }

  Future<String> record(ShoppingItem item, String? storeId) async {
    final key = item.normalizedName;
    final locale = item.locale;
    final previous = await _recordedVote(item);
    // A settings restore can bring back the same token under an older product key.
    final token =
        previous != null &&
            (previous.locale != locale || previous.productKey != key)
        ? const Uuid().v4()
        : item.observationToken ?? const Uuid().v4();
    await _ensure(locale, key);
    final association = _association(locale, key);
    final current = await association.getSingle();
    if (current.pinnedStoreId != null && current.pinnedStoreId != storeId) {
      await (_db.update(_db.storeAssociations)..where(
            (row) => row.locale.equals(locale) & row.productKey.equals(key),
          ))
          .write(const StoreAssociationsCompanion(pinnedStoreId: Value(null)));
    }
    await _db
        .into(_db.storeObservations)
        .insertOnConflictUpdate(
          StoreObservationsCompanion.insert(
            token: token,
            locale: locale,
            productKey: key,
            storeId: Value(storeId),
            observationOrder: await _db.nextShoppingSequence(),
          ),
        );
    await _trim(locale, key);
    return token;
  }

  Future<void> transfer(ShoppingItem item, String key) async {
    final token = item.observationToken;
    if (token == null || item.normalizedName == key) return;
    final observation = await _recordedVote(item);
    if (observation == null ||
        observation.locale != item.locale ||
        observation.productKey != item.normalizedName) {
      return;
    }
    await _ensure(item.locale, key);
    await (_db.update(_db.storeObservations)
          ..where((row) => row.token.equals(token)))
        .write(StoreObservationsCompanion(productKey: Value(key)));
    await _trim(item.locale, key);
    await _discardEmpty();
  }

  Future<void> setAutomatic(bool enabled) => _db
      .update(_db.preferences)
      .write(PreferencesCompanion(autoAssignStores: Value(enabled)));

  Future<void> pin(String locale, String key, String? storeId) =>
      _db.transaction(() async {
        await _ensure(locale, key);
        await (_db.update(_db.storeAssociations)..where(
              (row) => row.locale.equals(locale) & row.productKey.equals(key),
            ))
            .write(StoreAssociationsCompanion(pinnedStoreId: Value(storeId)));
        await _discardEmpty();
      });

  Future<void> reset({String? locale, String? key}) {
    final statement = _db.delete(_db.storeAssociations);
    if (locale != null && key != null) {
      statement.where(
        (row) => row.locale.equals(locale) & row.productKey.equals(key),
      );
    }
    return statement.go();
  }

  Stream<List<LearnedAssociation>> watch() => _db
      .customSelect(
        'SELECT product_key FROM store_associations ORDER BY product_key',
        readsFrom: {_db.storeAssociations, _db.storeObservations},
      )
      .watch()
      .asyncMap(
        (_) => _db.transaction(() async {
          final rows = await (_db.select(
            _db.storeAssociations,
          )..orderBy([(row) => OrderingTerm.asc(row.productKey)])).get();
          return Future.wait(rows.map(_summary));
        }),
      );

  Future<void> discardEmpty() => _discardEmpty();

  Future<StoreObservation?> _recordedVote(ShoppingItem item) async {
    final token = item.observationToken;
    if (token == null) return null;
    return (_db.select(
      _db.storeObservations,
    )..where((row) => row.token.equals(token))).getSingleOrNull();
  }

  Future<LearnedAssociation> _summary(StoreAssociation row) async {
    final votes = await _votes(row.locale, row.productKey);
    final counts = <String, int>{};
    for (final id in votes.map((vote) => vote.storeId).whereType<String>()) {
      counts.update(id, (count) => count + 1, ifAbsent: () => 1);
    }
    final suggested = learnedStore(
      votes.map((vote) => vote.storeId),
      pinnedStoreId: row.pinnedStoreId,
    );
    return (
      key: row.productKey,
      locale: row.locale,
      pinned: row.pinnedStoreId,
      suggested: suggested,
      votes: votes.length,
      supportingVotes: suggested == null
          ? counts.values.fold<int>(
              0,
              (max, count) => count > max ? count : max,
            )
          : counts[suggested] ?? 0,
    );
  }

  SimpleSelectStatement<StoreAssociations, StoreAssociation> _association(
    String locale,
    String key,
  ) => _db.select(_db.storeAssociations)
    ..where((row) => row.locale.equals(locale) & row.productKey.equals(key));

  Future<List<StoreObservation>> _votes(String locale, String key) =>
      (_db.select(_db.storeObservations)
            ..where(
              (row) => row.locale.equals(locale) & row.productKey.equals(key),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.observationOrder)]))
          .get();

  Future<void> _ensure(String locale, String key) => _db
      .into(_db.storeAssociations)
      .insert(
        StoreAssociationsCompanion.insert(locale: locale, productKey: key),
        mode: InsertMode.insertOrIgnore,
      );

  Future<void> _trim(String locale, String key) async {
    final votes = await _votes(locale, key);
    if (votes.length <= 5) return;
    await (_db.delete(_db.storeObservations)..where(
          (row) => row.token.isIn(votes.skip(5).map((vote) => vote.token)),
        ))
        .go();
  }

  Future<void> _discardEmpty() => _db.customUpdate(
    'DELETE FROM store_associations WHERE pinned_store_id IS NULL AND NOT EXISTS ('
    'SELECT 1 FROM store_observations WHERE store_observations.locale = store_associations.locale '
    'AND store_observations.product_key = store_associations.product_key)',
    updates: {_db.storeAssociations},
    updateKind: UpdateKind.delete,
  );
}
