import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../../core/errors/repository_exception.dart';
import '../domain/category.dart';
import '../domain/nearby_place.dart';

class NearbyPlacesRepository {
  NearbyPlacesRepository({http.Client? client}) : _client = client;

  static const _cacheTtl = Duration(minutes: 5);
  static const _requestTimeout = Duration(seconds: 8);
  static final _cache = <String, _NearbyPlacesCacheEntry>{};
  static final _overpassUris = [
    Uri.parse('https://overpass-api.de/api/interpreter'),
    Uri.parse('https://overpass.kumi.systems/api/interpreter'),
    Uri.parse('https://overpass.openstreetmap.ru/api/interpreter'),
  ];

  final http.Client? _client;

  Future<List<NearbyPlace>> searchNearbyPlaces({
    required double latitude,
    required double longitude,
    Category? category,
    int radiusMeters = 3000,
  }) async {
    final client = _client ?? http.Client();
    final shouldClose = _client == null;
    final shouldUseCache = _client == null;
    final cacheKey = _cacheKey(latitude, longitude, radiusMeters, category);
    final cached = _cache[cacheKey];
    if (shouldUseCache && cached != null && !cached.isExpired) {
      return cached.places;
    }

    final criteria = _criteriaForCategory(category);
    final tagQuery = _buildQuery(
      latitude,
      longitude,
      radiusMeters,
      criteria,
      includeKeywords: false,
    );

    try {
      List<NearbyPlace> tagPlaces;
      try {
        tagPlaces = await _searchWithClient(client: client, query: tagQuery);
      } on RepositoryException {
        if (_client != null) rethrow;
        final fallbackPlaces = await _searchNominatimFallback(
          client: client,
          latitude: latitude,
          longitude: longitude,
          radiusMeters: radiusMeters,
          criteria: criteria,
        );
        if (shouldUseCache) {
          _cache[cacheKey] = _NearbyPlacesCacheEntry(
            fallbackPlaces,
            DateTime.now(),
          );
        }
        return fallbackPlaces;
      }

      final places = await _resolveEmptyTagSearch(
        client: client,
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
        criteria: criteria,
        tagPlaces: tagPlaces,
      );

      if (shouldUseCache) {
        _cache[cacheKey] = _NearbyPlacesCacheEntry(places, DateTime.now());
      }

      return places;
    } finally {
      if (shouldClose) client.close();
    }
  }

  Future<List<NearbyPlace>> _resolveEmptyTagSearch({
    required http.Client client,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required _SearchCriteria criteria,
    required List<NearbyPlace> tagPlaces,
  }) async {
    if (tagPlaces.isNotEmpty || criteria.keywords.isEmpty) return tagPlaces;

    if (radiusMeters <= 10000) {
      return _searchKeywordFallback(
        client: client,
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
        criteria: criteria,
      );
    }

    if (_client != null) return tagPlaces;
    return _searchNominatimFallback(
      client: client,
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      criteria: criteria,
    );
  }

  Future<List<NearbyPlace>> _searchNominatimFallback({
    required http.Client client,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required _SearchCriteria criteria,
  }) async {
    if (criteria.keywords.isEmpty) return const [];

    final latRadiusDegrees = radiusMeters / 111320;
    final lonRadiusDegrees =
        radiusMeters / (111320 * math.cos(_degreesToRadians(latitude)).abs());
    final left = longitude - lonRadiusDegrees;
    final right = longitude + lonRadiusDegrees;
    final top = latitude + latRadiusDegrees;
    final bottom = latitude - latRadiusDegrees;
    final query = criteria.keywords.first;
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'q': query,
      'limit': '30',
      'addressdetails': '1',
      'bounded': '1',
      'viewbox': '$left,$top,$right,$bottom',
    });

    try {
      final response = await client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'Servio/1.0 (OpenStreetMap nearby places)',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) return const [];

      final places = decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => _mapNominatimPlace(
              item,
              latitude: latitude,
              longitude: longitude,
              radiusMeters: radiusMeters,
            ),
          )
          .whereType<NearbyPlace>()
          .toList();

      final unique = <String, NearbyPlace>{};
      for (final place in places) {
        unique[place.id] = place;
      }
      return unique.values.toList();
    } on Object {
      return const [];
    }
  }

  Future<List<NearbyPlace>> _searchWithClient({
    required http.Client client,
    required String query,
  }) {
    return _client == null
        ? _searchFastestEndpoint(client: client, query: query)
        : _searchSequentially(client: client, query: query);
  }

  Future<List<NearbyPlace>> _searchKeywordFallback({
    required http.Client client,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required _SearchCriteria criteria,
  }) async {
    if (radiusMeters > 10000) return const [];

    final query = _buildQuery(
      latitude,
      longitude,
      radiusMeters,
      criteria,
      includeKeywords: true,
    );

    try {
      return await _searchWithClient(client: client, query: query);
    } on RepositoryException {
      return const [];
    }
  }

  Future<List<NearbyPlace>> _searchSequentially({
    required http.Client client,
    required String query,
  }) async {
    RepositoryException? lastFailure;

    for (final uri in _overpassUris) {
      try {
        return await _fetchPlaces(client: client, uri: uri, query: query);
      } on RepositoryException catch (error) {
        lastFailure = error;
      }
    }

    throw lastFailure ??
        const RepositoryException(
          RepositoryFailureType.network,
          'Yakındaki yerler alınamadı. Lütfen tekrar deneyin.',
          code: 'overpass_unavailable',
        );
  }

  Future<List<NearbyPlace>> _searchFastestEndpoint({
    required http.Client client,
    required String query,
  }) async {
    final pending = <int, Future<List<NearbyPlace>>>{};
    for (var i = 0; i < _overpassUris.length; i++) {
      pending[i] = _fetchPlaces(
        client: client,
        uri: _overpassUris[i],
        query: query,
      );
    }

    RepositoryException? lastFailure;
    while (pending.isNotEmpty) {
      final completed = await Future.any(
        pending.entries.map(
          (entry) async => (
            index: entry.key,
            result: await entry.value.then<_EndpointResult>(
              _EndpointSuccess.new,
              onError: (Object error) {
                return _EndpointFailure(_repositoryExceptionFor(error));
              },
            ),
          ),
        ),
      );

      pending.remove(completed.index);
      switch (completed.result) {
        case _EndpointSuccess(:final places):
          return places;
        case _EndpointFailure(:final failure):
          lastFailure = failure;
      }
    }

    throw lastFailure ??
        const RepositoryException(
          RepositoryFailureType.network,
          'Yakındaki yerler alınamadı. Lütfen tekrar deneyin.',
          code: 'overpass_unavailable',
        );
  }

  Future<List<NearbyPlace>> _fetchPlaces({
    required http.Client client,
    required Uri uri,
    required String query,
  }) async {
    try {
      final response = await client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type':
                  'application/x-www-form-urlencoded; charset=utf-8',
              'User-Agent': 'Servio/1.0 (OpenStreetMap nearby places)',
            },
            body: {'data': query},
          )
          .timeout(_requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw RepositoryException(
          RepositoryFailureType.network,
          'Yakındaki yerler alınamadı. Lütfen tekrar deneyin.',
          code: response.statusCode.toString(),
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) return const [];

      final elements = decoded['elements'];
      if (elements is! List) return const [];

      return elements
          .whereType<Map<String, dynamic>>()
          .map(_mapElement)
          .whereType<NearbyPlace>()
          .toList();
    } on TimeoutException {
      throw const RepositoryException(
        RepositoryFailureType.network,
        'Yakındaki yerler alınamadı. Lütfen tekrar deneyin.',
        code: 'timeout',
      );
    } on http.ClientException catch (error) {
      throw RepositoryException(
        RepositoryFailureType.network,
        'Yakındaki yerler alınamadı. Bağlantınızı kontrol edin.',
        code: error.message,
      );
    } on FormatException catch (error) {
      throw RepositoryException(
        RepositoryFailureType.database,
        'Harita verisi okunamadı.',
        code: error.message,
      );
    }
  }

  static RepositoryException _repositoryExceptionFor(Object error) {
    if (error is RepositoryException) return error;
    return RepositoryException(
      RepositoryFailureType.network,
      'Yakındaki yerler alınamadı. Lütfen tekrar deneyin.',
      code: error.toString(),
    );
  }

  String _buildQuery(
    double latitude,
    double longitude,
    int radiusMeters,
    _SearchCriteria criteria, {
    required bool includeKeywords,
  }) {
    final filters = <String>[];

    for (final entry in criteria.tagValues.entries) {
      filters.add('[${entry.key}~"^(${_regex(entry.value)})\$",i]');
    }

    if (includeKeywords && criteria.keywords.isNotEmpty) {
      final keywordRegex = _regex(criteria.keywords);
      filters
        ..add('[name~"($keywordRegex)",i]')
        ..add('[brand~"($keywordRegex)",i]')
        ..add('[operator~"($keywordRegex)",i]');
    }

    final clauses = filters
        .expand(
          (filter) => [
            'node(around:$radiusMeters,$latitude,$longitude)$filter;',
            'way(around:$radiusMeters,$latitude,$longitude)$filter;',
          ],
        )
        .join('\n');

    return '''
[out:json][timeout:8];
(
$clauses
);
out tags center qt 30;
''';
  }

  _SearchCriteria _criteriaForCategory(Category? category) {
    final text = _normalizedCategoryText(category);

    if (text.contains('elektrik')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['electrician'],
          'shop': ['electrical', 'electronics', 'lighting'],
          'office': ['electrician'],
        },
        keywords: ['elektrik', 'electric', 'electrician', 'aydınlatma'],
      );
    }

    if (text.contains('tesisat') ||
        text.contains('sihhi') ||
        text.contains('su-')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['plumber'],
          'shop': ['bathroom_furnishing', 'hardware'],
        },
        keywords: ['tesisat', 'sıhhi', 'sihhi', 'plumber', 'su tesisat'],
      );
    }

    if (text.contains('klima') ||
        text.contains('kombi') ||
        text.contains('isitma')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['heating', 'electronics', 'appliance'],
          'craft': ['hvac', 'plumber'],
        },
        keywords: ['klima', 'kombi', 'ısıtma', 'isitma', 'hvac', 'heating'],
      );
    }

    if (text.contains('boya') || text.contains('boyaci')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['painter'],
          'shop': ['paint', 'doityourself'],
        },
        keywords: ['boya', 'boyacı', 'boyaci', 'paint', 'painter'],
      );
    }

    if (text.contains('mobilya') ||
        text.contains('montaj') ||
        text.contains('marangoz')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['carpenter'],
          'shop': ['furniture'],
        },
        keywords: ['mobilya', 'montaj', 'marangoz', 'carpenter', 'furniture'],
      );
    }

    if (text.contains('cilingir')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['locksmith'],
          'shop': ['locksmith'],
        },
        keywords: ['çilingir', 'cilingir', 'anahtar', 'locksmith'],
      );
    }

    if (text.contains('cam')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['glaziery'],
          'shop': ['windows'],
        },
        keywords: ['cam', 'camcı', 'camci', 'glazier', 'glass'],
      );
    }

    if (text.contains('tadilat') ||
        text.contains('tamir') ||
        text.contains('usta')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['builder'],
          'shop': ['doityourself', 'hardware'],
        },
        keywords: ['tadilat', 'tamir', 'usta', 'builder', 'repair'],
      );
    }

    if (text.contains('bahce')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['garden_centre', 'florist'],
          'craft': ['gardener'],
        },
        keywords: ['bahçe', 'bahce', 'garden', 'gardener', 'peyzaj'],
      );
    }

    if (text.contains('temiz')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['laundry', 'dry_cleaning'],
          'craft': ['cleaner'],
          'office': ['cleaning'],
        },
        keywords: ['temizlik', 'cleaning', 'cleaner', 'kuru temizleme'],
      );
    }

    if (text.contains('nakliye') || text.contains('lojistik')) {
      return const _SearchCriteria(
        tagValues: {
          'amenity': ['vehicle_rental'],
          'office': ['logistics'],
          'shop': ['truck'],
        },
        keywords: ['nakliye', 'lojistik', 'logistics', 'kargo', 'tasimacilik'],
      );
    }

    if (text.contains('elektronik')) {
      return const _SearchCriteria(
        tagValues: {
          'craft': ['electronics_repair'],
          'shop': ['electronics', 'mobile_phone'],
        },
        keywords: ['elektronik', 'telefon', 'tamir', 'repair', 'electronics'],
      );
    }

    if (text.contains('beyaz') || text.contains('esya')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['appliance', 'electronics'],
        },
        keywords: ['beyaz eşya', 'beyaz esya', 'servis', 'appliance'],
      );
    }

    if (text.contains('bilgisayar') || text.contains('it')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['computer'],
          'craft': ['computer_repair'],
        },
        keywords: ['bilgisayar', 'computer', 'it', 'teknik servis'],
      );
    }

    if (text.contains('arac') ||
        text.contains('oto') ||
        text.contains('servis')) {
      return const _SearchCriteria(
        tagValues: {
          'shop': ['car_repair', 'tyres', 'car_parts'],
          'amenity': ['vehicle_inspection', 'fuel'],
          'craft': ['mechanic'],
        },
        keywords: ['oto', 'arac', 'servis', 'car repair', 'mechanic'],
      );
    }

    return const _SearchCriteria(
      tagValues: {
        'craft': [
          'electrician',
          'plumber',
          'hvac',
          'painter',
          'carpenter',
          'locksmith',
          'glaziery',
          'builder',
          'electronics_repair',
          'computer_repair',
          'mechanic',
        ],
        'shop': [
          'paint',
          'electrical',
          'heating',
          'hardware',
          'doityourself',
          'electronics',
          'computer',
          'appliance',
          'car_repair',
          'tyres',
          'car_parts',
        ],
        'amenity': ['vehicle_inspection', 'vehicle_rental'],
        'office': ['logistics', 'cleaning', 'electrician'],
      },
      keywords: [],
    );
  }

  String _cacheKey(
    double latitude,
    double longitude,
    int radiusMeters,
    Category? category,
  ) {
    final roundedLat = latitude.toStringAsFixed(3);
    final roundedLon = longitude.toStringAsFixed(3);
    return 'v4:$roundedLat:$roundedLon:$radiusMeters:${category?.slug ?? 'all'}';
  }

  String _regex(Iterable<String> values) {
    return values.map(RegExp.escape).join('|');
  }

  String _normalizedCategoryText(Category? category) {
    if (category == null) return '';
    return '${category.slug} ${category.name}'
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('İ', 'i')
        .replaceAll('ç', 'c')
        .replaceAll('ğ', 'g')
        .replaceAll('ö', 'o')
        .replaceAll('ş', 's')
        .replaceAll('ü', 'u');
  }

  NearbyPlace? _mapElement(Map<String, dynamic> element) {
    final tags = element['tags'];
    if (tags is! Map<String, dynamic>) return null;

    final name =
        _stringTag(tags, 'name') ??
        _stringTag(tags, 'brand') ??
        _stringTag(tags, 'operator') ??
        _categoryLabel(tags);
    if (name.trim().isEmpty) return null;

    final point = _pointForElement(element);
    if (point == null) return null;

    final osmType = element['type'] as String? ?? 'node';
    final osmId = (element['id'] as num?)?.toInt();
    if (osmId == null) return null;

    return NearbyPlace(
      id: '$osmType/$osmId',
      osmType: osmType,
      osmId: osmId,
      name: name,
      categoryLabel: _categoryLabel(tags),
      categoryKey: _categoryKey(tags),
      latitude: point.latitude,
      longitude: point.longitude,
      address: _address(tags),
      phone: _stringTag(tags, 'phone') ?? _stringTag(tags, 'contact:phone'),
      website:
          _stringTag(tags, 'website') ?? _stringTag(tags, 'contact:website'),
    );
  }

  NearbyPlace? _mapNominatimPlace(
    Map<String, dynamic> item, {
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) {
    final lat = double.tryParse(item['lat']?.toString() ?? '');
    final lon = double.tryParse(item['lon']?.toString() ?? '');
    if (lat == null || lon == null) return null;

    final distanceMeters = _distanceMeters(latitude, longitude, lat, lon);
    if (distanceMeters > radiusMeters) return null;

    final osmId = int.tryParse(item['osm_id']?.toString() ?? '');
    if (osmId == null) return null;

    final osmType = _nominatimOsmType(item['osm_type']?.toString());
    final categoryKey = item['type']?.toString();
    final category = item['category']?.toString();
    final name =
        _nominatimName(item) ?? categoryKey ?? category ?? 'Hizmet noktası';

    return NearbyPlace(
      id: '$osmType/$osmId',
      osmType: osmType,
      osmId: osmId,
      name: name,
      categoryLabel: _humanize(categoryKey ?? category ?? 'service'),
      categoryKey: categoryKey ?? category ?? 'service',
      latitude: lat,
      longitude: lon,
      address: item['display_name']?.toString(),
    );
  }

  String? _nominatimName(Map<String, dynamic> item) {
    final name = item['name'];
    if (name is String && name.trim().isNotEmpty) return name.trim();

    final address = item['address'];
    if (address is Map<String, dynamic>) {
      for (final value in address.values) {
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
    }

    return null;
  }

  String _nominatimOsmType(String? type) {
    switch (type) {
      case 'node':
      case 'way':
      case 'relation':
        return type!;
      case 'N':
        return 'node';
      case 'W':
        return 'way';
      case 'R':
        return 'relation';
      default:
        return 'node';
    }
  }

  double _distanceMeters(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusMeters * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _degreesToRadians(double degrees) => degrees * math.pi / 180;

  _Point? _pointForElement(Map<String, dynamic> element) {
    final lat = (element['lat'] as num?)?.toDouble();
    final lon = (element['lon'] as num?)?.toDouble();
    if (lat != null && lon != null) {
      return _Point(latitude: lat, longitude: lon);
    }

    final center = element['center'];
    if (center is! Map<String, dynamic>) return null;
    final centerLat = (center['lat'] as num?)?.toDouble();
    final centerLon = (center['lon'] as num?)?.toDouble();
    if (centerLat == null || centerLon == null) return null;
    return _Point(latitude: centerLat, longitude: centerLon);
  }

  String _categoryLabel(Map<String, dynamic> tags) {
    final key = _categoryKey(tags);
    if (key != 'service') return _humanize(key);
    return 'Hizmet noktası';
  }

  String _categoryKey(Map<String, dynamic> tags) {
    return _stringTag(tags, 'craft') ??
        _stringTag(tags, 'shop') ??
        _stringTag(tags, 'amenity') ??
        _stringTag(tags, 'office') ??
        'service';
  }

  String? _address(Map<String, dynamic> tags) {
    final full = _stringTag(tags, 'addr:full');
    if (full != null) return full;

    final parts = [
      _stringTag(tags, 'addr:street'),
      _stringTag(tags, 'addr:housenumber'),
      _stringTag(tags, 'addr:district'),
      _stringTag(tags, 'addr:city'),
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();

    if (parts.isEmpty) return null;
    return parts.join(', ');
  }

  String? _stringTag(Map<String, dynamic> tags, String key) {
    final value = tags[key];
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  String _humanize(String value) {
    return value
        .split(RegExp(r'[_\s-]+'))
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

sealed class _EndpointResult {
  const _EndpointResult();
}

class _EndpointSuccess extends _EndpointResult {
  const _EndpointSuccess(this.places);

  final List<NearbyPlace> places;
}

class _EndpointFailure extends _EndpointResult {
  const _EndpointFailure(this.failure);

  final RepositoryException failure;
}

class _Point {
  const _Point({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class _SearchCriteria {
  const _SearchCriteria({required this.tagValues, required this.keywords});

  final Map<String, List<String>> tagValues;
  final List<String> keywords;
}

class _NearbyPlacesCacheEntry {
  const _NearbyPlacesCacheEntry(this.places, this.createdAt);

  final List<NearbyPlace> places;
  final DateTime createdAt;

  bool get isExpired =>
      DateTime.now().difference(createdAt) > NearbyPlacesRepository._cacheTtl;
}
