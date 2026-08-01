import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:servio/features/catalog/data/nearby_places_repository.dart';
import 'package:servio/features/catalog/domain/category.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  group('NearbyPlacesRepository', () {
    late MockHttpClient client;
    late NearbyPlacesRepository repository;

    setUp(() {
      client = MockHttpClient();
      repository = NearbyPlacesRepository(client: client);
    });

    test('parses nearby OSM node and way results', () async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async => http.Response('''
{
  "elements": [
    {
      "type": "node",
      "id": 11,
      "lat": 40.1,
      "lon": 29.1,
      "tags": {
        "name": "Ali Boya",
        "shop": "paint",
        "addr:city": "Istanbul",
        "phone": "5551234567"
      }
    },
    {
      "type": "way",
      "id": 12,
      "center": {"lat": 40.2, "lon": 29.2},
      "tags": {
        "name": "Kaya Klima",
        "craft": "hvac",
        "website": "https://example.com"
      }
    }
  ]
}
''', 200),
      );

      final result = await repository.searchNearbyPlaces(
        latitude: 40,
        longitude: 29,
      );

      expect(result, hasLength(2));
      expect(result.first.id, 'node/11');
      expect(result.first.name, 'Ali Boya');
      expect(result.first.categoryLabel, 'Paint');
      expect(result.first.categoryKey, 'paint');
      expect(result.first.address, 'Istanbul');
      expect(result.first.phone, '5551234567');
      expect(result.last.id, 'way/12');
      expect(result.last.latitude, 40.2);
      expect(result.last.longitude, 29.2);
      expect(result.last.website, 'https://example.com');
    });

    test('uses category-specific Overpass filters', () async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{"elements":[]}', 200));

      await repository.searchNearbyPlaces(
        latitude: 40,
        longitude: 29,
        category: const Category(
          id: 'cat-boyaci',
          name: 'Boyacı',
          slug: 'boyaci',
        ),
      );

      final body =
          verify(
                () => client.post(
                  any(),
                  headers: any(named: 'headers'),
                  body: captureAny(named: 'body'),
                ),
              ).captured.first
              as Map<String, String>;
      expect(body['data'], contains('[craft~"^(painter)\$",i]'));
      expect(body['data'], contains('[shop~"^(paint|doityourself)\$",i]'));
      expect(body['data'], contains('paint|doityourself'));
      expect(body['data'], contains('around:3000,40.0,29.0'));
      expect(body['data'], isNot(contains('relation(around:')));
      expect(body['data'], contains('out tags center qt 30;'));
    });

    test('uses one combined query for all categories', () async {
      final requestedUris = <Uri>[];
      final requestedBodies = <Map<String, String>>[];
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((invocation) async {
        requestedUris.add(invocation.positionalArguments.first as Uri);
        requestedBodies.add(
          invocation.namedArguments[#body] as Map<String, String>,
        );
        return http.Response('{"elements":[]}', 200);
      });

      final result = await repository.searchNearbyPlaces(
        latitude: 40.396,
        longitude: 30.492,
      );

      expect(result, isEmpty);
      expect(requestedUris, hasLength(1));
      expect(requestedUris.single.host, 'maps.mail.ru');
      expect(requestedBodies, hasLength(1));
      final query = requestedBodies.single['data'];
      expect(query, contains('electrician|plumber|hvac|painter'));
      expect(query, contains('car_repair|tyres|car_parts'));
      expect(query, contains('furniture|locksmith|windows'));
      expect(query, contains('laundry|dry_cleaning|truck'));
      expect(query, contains('vehicle_inspection|vehicle_rental'));
      expect(query, contains('logistics|cleaning|electrician'));
      expect(query, isNot(contains('[name~')));
    });

    test('uses keyword fallback only when tag search is empty', () async {
      var callCount = 0;
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return http.Response('{"elements":[]}', 200);
        }
        return http.Response('''
{
  "elements": [
    {
      "type": "node",
      "id": 21,
      "lat": 40.3,
      "lon": 29.3,
      "tags": {
        "name": "Yildiz Elektrik"
      }
    }
  ]
}
''', 200);
      });

      final result = await repository.searchNearbyPlaces(
        latitude: 40,
        longitude: 29,
        category: const Category(
          id: 'cat-elektrik',
          name: 'Elektrik',
          slug: 'elektrik',
        ),
      );

      expect(result.single.name, 'Yildiz Elektrik');
      final bodies = verify(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: captureAny(named: 'body'),
        ),
      ).captured.cast<Map<String, String>>();
      expect(bodies.first['data'], isNot(contains('[name~')));
      expect(bodies.last['data'], contains('[name~"(elektrik|electric'));
    });

    test('tries fallback endpoint when first endpoint fails', () async {
      var callCount = 0;
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return http.Response('busy', 504);
        }
        return http.Response('{"elements":[]}', 200);
      });

      final result = await repository.searchNearbyPlaces(
        latitude: 40,
        longitude: 29,
      );

      expect(result, isEmpty);
      verify(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).called(2);
    });

    test('throws repository exception on non-success response', () async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('error', 429));

      expect(
        () => repository.searchNearbyPlaces(latitude: 40, longitude: 29),
        throwsA(isA<Exception>()),
      );
    });
  });
}
