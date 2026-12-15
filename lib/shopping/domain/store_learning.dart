String? learnedStore(Iterable<String?> observations, {String? pinnedStoreId}) {
  if (pinnedStoreId != null) return pinnedStoreId;
  final window = observations.take(5).toList();
  final counts = <String, int>{};
  for (final id in window.whereType<String>()) {
    counts.update(id, (count) => count + 1, ifAbsent: () => 1);
  }
  for (final entry in counts.entries) {
    if (entry.value >= 3 && entry.value * 5 >= window.length * 4) {
      return entry.key;
    }
  }
  return null;
}
