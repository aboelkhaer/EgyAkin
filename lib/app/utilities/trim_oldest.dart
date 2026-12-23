/// Drops the oldest entries of an in-memory cache until [max] are left, and
/// returns what was dropped. Dart maps keep their insertion order.
List<V> trimOldest<K, V>(Map<K, V> cache, int max) {
  final dropped = <V>[];
  while (cache.length > max) {
    dropped.add(cache.remove(cache.keys.first) as V);
  }
  return dropped;
}
