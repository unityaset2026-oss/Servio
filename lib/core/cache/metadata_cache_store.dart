import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheEntry {
  const CacheEntry({
    required this.payload,
    required this.fetchedAt,
    required this.version,
  });

  final String payload;
  final int fetchedAt;
  final int version;

  bool isExpired(Duration ttl) {
    final age = DateTime.now().millisecondsSinceEpoch - fetchedAt;
    return age > ttl.inMilliseconds;
  }
}

class MetadataCacheStore {
  const MetadataCacheStore._();

  static const _keyCategories = 'cache_categories';
  static const _keyCities = 'cache_cities';
  static const _keyRegions = 'cache_regions';
  static const _keyDocTypes = 'cache_doc_types';

  static const ttlCategories = Duration(hours: 24);
  static const ttlCities = Duration(days: 7);
  static const ttlRegions = Duration(days: 7);
  static const ttlDocTypes = Duration(hours: 24);

  static Future<SharedPreferences> get _prefs =>
      SharedPreferences.getInstance();

  static Future<CacheEntry?> read(String key) async {
    final prefs = await _prefs;
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return CacheEntry(
        payload: json['p'] as String,
        fetchedAt: json['f'] as int,
        version: json['v'] as int,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, String payload, int version) async {
    final prefs = await _prefs;
    final entry = jsonEncode({
      'p': payload,
      'f': DateTime.now().millisecondsSinceEpoch,
      'v': version,
    });
    await prefs.setString(key, entry);
  }

  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.remove(_keyCategories);
    await prefs.remove(_keyCities);
    await prefs.remove(_keyRegions);
    await prefs.remove(_keyDocTypes);
  }

  static String get keyCategories => _keyCategories;
  static String get keyCities => _keyCities;
  static String get keyRegions => _keyRegions;
  static String get keyDocTypes => _keyDocTypes;
}
