import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/services/chat_nearby_places_service.dart';

void main() {
  test('loads and maps nearby Google Places results', () async {
    final dio = Dio();
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'places': [
                  {
                    'id': 'place-1',
                    'displayName': {'text': 'Central Market'},
                    'formattedAddress': 'Phnom Penh, Cambodia',
                    'location': {'latitude': 11.5697, 'longitude': 104.9211},
                  },
                ],
              },
            ),
          );
        },
      ),
    );
    final service = ChatNearbyPlacesService(dio: dio, apiKey: 'test-key');

    final places = await service.fetch(
      latitude: 11.5564,
      longitude: 104.9282,
      radiusMetres: 1200,
    );

    expect(places, hasLength(1));
    expect(places.single.title, 'Central Market');
    expect(places.single.googlePlaceId, 'place-1');
    expect(capturedRequest?.headers['X-Goog-Api-Key'], 'test-key');
    expect(capturedRequest?.data, {
      'maxResultCount': 20,
      'rankPreference': 'DISTANCE',
      'locationRestriction': {
        'circle': {
          'center': {'latitude': 11.5564, 'longitude': 104.9282},
          'radius': 1200.0,
        },
      },
    });
  });

  test('does not issue a nearby request without an API key', () async {
    final dio = Dio();
    var requested = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requested = true;
          handler.reject(
            DioException(requestOptions: options, message: 'unexpected'),
          );
        },
      ),
    );

    final places = await ChatNearbyPlacesService(
      dio: dio,
      apiKey: ' ',
    ).fetch(latitude: 11.5564, longitude: 104.9282);

    expect(places, isEmpty);
    expect(requested, isFalse);
  });

  test('searches places with a location bias', () async {
    final dio = Dio();
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'places': [
                  {
                    'id': 'searched-place',
                    'displayName': {'text': 'Royal Palace'},
                    'formattedAddress': 'Samdach Sothearos Blvd',
                    'location': {'latitude': 11.5638, 'longitude': 104.9317},
                  },
                ],
              },
            ),
          );
        },
      ),
    );

    final places = await ChatNearbyPlacesService(
      dio: dio,
      apiKey: 'test-key',
    ).search(query: 'Royal Palace', latitude: 11.5564, longitude: 104.9282);

    expect(places.single.title, 'Royal Palace');
    expect(capturedRequest?.path, contains('places:searchText'));
    expect(capturedRequest?.data, {
      'textQuery': 'Royal Palace',
      'maxResultCount': 12,
      'locationBias': {
        'circle': {
          'center': {'latitude': 11.5564, 'longitude': 104.9282},
          'radius': 50000.0,
        },
      },
    });
  });
}
