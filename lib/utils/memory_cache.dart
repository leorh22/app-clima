class MemoryCache<T> {
  final Map<String, _Entry<T>> _map = {};

  void set(String key, T value, {Duration ttl = const Duration(minutes: 5)}) {
    _map[key] = _Entry(value, DateTime.now().add(ttl));
  }

  T? get(String key) {
    final e = _map[key];
    if (e == null) return null;
    if (DateTime.now().isAfter(e.expiresAt)) {
      _map.remove(key);
      return null;
    }
    return e.value;
  }
}

class _Entry<T> {
  final T value;
  final DateTime expiresAt;
  _Entry(this.value, this.expiresAt);
}