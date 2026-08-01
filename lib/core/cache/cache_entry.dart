class CacheEntry<T> {
  const CacheEntry({
    required this.data,
    required this.fetchedAt,
    required this.version,
  });

  final T data;
  final int fetchedAt;
  final int version;

  Duration get age {
    final elapsed = DateTime.now().millisecondsSinceEpoch - fetchedAt;
    return Duration(milliseconds: elapsed);
  }

  bool isExpired(Duration ttl) {
    return age > ttl;
  }
}
