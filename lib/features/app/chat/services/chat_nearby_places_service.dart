import 'package:dio/dio.dart';
import 'package:travel_project/core/env/app_env.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';

class ChatNearbyPlacesService {
  ChatNearbyPlacesService({Dio? dio, String? apiKey})
    : _dio = dio ?? Dio(),
      _apiKey = apiKey;

  static const _endpoint =
      'https://places.googleapis.com/v1/places:searchNearby';
  static const _textSearchEndpoint =
      'https://places.googleapis.com/v1/places:searchText';

  final Dio _dio;
  final String? _apiKey;

  Future<List<ChatLocation>> fetch({
    required double latitude,
    required double longitude,
    double radiusMetres = 1500,
    int limit = 20,
  }) async {
    final apiKey = _apiKey ?? AppEnv.googleMapAPIkey;
    if (apiKey.trim().isEmpty) return const [];

    final response = await _dio.post<Map<String, dynamic>>(
      _endpoint,
      data: {
        'maxResultCount': limit.clamp(1, 20),
        'rankPreference': 'DISTANCE',
        'locationRestriction': {
          'circle': {
            'center': {'latitude': latitude, 'longitude': longitude},
            'radius': radiusMetres.clamp(1, 50000),
          },
        },
      },
      options: Options(
        headers: {
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.location',
        },
      ),
    );

    final places = response.data?['places'];
    if (places is! List) return const [];

    return places
        .whereType<Map<String, dynamic>>()
        .map(_parsePlace)
        .whereType<ChatLocation>()
        .toList(growable: false);
  }

  Future<List<ChatLocation>> search({
    required String query,
    double? latitude,
    double? longitude,
    int limit = 12,
  }) async {
    final trimmedQuery = query.trim();
    final apiKey = _apiKey ?? AppEnv.googleMapAPIkey;
    if (trimmedQuery.isEmpty || apiKey.trim().isEmpty) return const [];

    final data = <String, dynamic>{
      'textQuery': trimmedQuery,
      'maxResultCount': limit.clamp(1, 20),
    };
    if (latitude != null && longitude != null) {
      data['locationBias'] = {
        'circle': {
          'center': {'latitude': latitude, 'longitude': longitude},
          'radius': 50000.0,
        },
      };
    }

    final response = await _dio.post<Map<String, dynamic>>(
      _textSearchEndpoint,
      data: data,
      options: Options(
        headers: {
          'X-Goog-Api-Key': apiKey,
          'X-Goog-FieldMask':
              'places.id,places.displayName,places.formattedAddress,places.location',
        },
      ),
    );

    final places = response.data?['places'];
    if (places is! List) return const [];

    return places
        .whereType<Map<String, dynamic>>()
        .map(_parsePlace)
        .whereType<ChatLocation>()
        .toList(growable: false);
  }

  ChatLocation? _parsePlace(Map<String, dynamic> place) {
    final location = place['location'];
    final displayName = place['displayName'];
    if (location is! Map<String, dynamic>) return null;

    final latitude = location['latitude'];
    final longitude = location['longitude'];
    if (latitude is! num || longitude is! num) return null;

    final title = displayName is Map<String, dynamic>
        ? displayName['text'] as String?
        : null;
    if (title == null || title.trim().isEmpty) return null;

    return ChatLocation(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      title: title.trim(),
      address: place['formattedAddress'] as String?,
      googlePlaceId: place['id'] as String?,
    );
  }
}
