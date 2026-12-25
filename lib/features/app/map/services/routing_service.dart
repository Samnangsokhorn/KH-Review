import 'package:dio/dio.dart';
import 'package:travel_project/core/utils/distance_util.dart';
import '../map.dart';

/// Transport modes shown as tabs in the directions panel.
enum TravelMode { drive, motorbike, walk }

extension TravelModeX on TravelMode {
  String get label => switch (this) {
    .drive => 'Drive',
    .motorbike => 'Motorbike',
    .walk => 'Walk',
  };

  IconData get icon => switch (this) {
    .drive => Icons.directions_car_filled,
    .motorbike => Icons.two_wheeler,
    .walk => Icons.directions_walk,
  };

  /// `travelmode` value of the Google Maps URL API.
  String get googleMode => switch (this) {
    .drive => 'driving',
    .motorbike => 'two-wheeler',
    .walk => 'walking',
  };
}

class RouteStep {
  RouteStep({
    required this.type,
    required this.modifier,
    required this.name,
    required this.distanceM,
    required this.durationS,
    required this.location,
    required this.pointIndex,
    this.exit,
  });

  final String type; // turn, depart, arrive, roundabout, ...
  final String? modifier; // left, slight right, uturn, ...
  final String name; // road name (may be empty)
  final double distanceM,
      durationS; // length of THIS step (until next maneuver)
  final LatLng location; // where the maneuver happens
  final int pointIndex; // index in RouteInfo.points closest to the maneuver
  final int? exit; // roundabout exit number

  /// Khmer side / direction words.
  static const _dirKh = {
    'left': 'ឆ្វេង',
    'right': 'ស្តាំ',
    'straight': 'ត្រង់',
    'slight left': 'ឆ្វេងបន្តិច',
    'slight right': 'ស្តាំបន្តិច',
    'sharp left': 'ឆ្វេងខ្លាំង',
    'sharp right': 'ស្តាំខ្លាំង',
  };

  /// Khmer turn-by-turn instruction (used by the live banner).
  String get instruction {
    final onto = name.isEmpty ? '' : ' ចូលផ្លូវ $name';
    final dir = modifier ?? '';
    final side = _dirKh[dir] ?? '';
    switch (type) {
      case 'depart':
        return name.isEmpty
            ? 'ចាប់ផ្តើមធ្វើដំណើរ'
            : 'ចាប់ផ្តើមធ្វើដំណើរតាមផ្លូវ $name';
      case 'arrive':
        return 'អ្នកបានមកដល់ហើយ';
      case 'turn':
      case 'end of road':
        return dir == 'straight' || dir.isEmpty
            ? 'បន្តទៅត្រង់$onto'
            : dir == 'uturn'
            ? 'បត់ត្រឡប់ក្រោយ'
            : 'បត់$side$onto';
      case 'continue':
        return dir == 'straight' || dir.isEmpty
            ? 'បន្តទៅត្រង់$onto'
            : 'បន្តបត់$side$onto';
      case 'new name':
        return 'បន្តទៅមុខ$onto';
      case 'merge':
        return 'បញ្ចូលទៅផ្លូវ$side$onto';
      case 'on ramp':
        return 'ចូលតាមផ្លូវតភ្ជាប់$onto';
      case 'off ramp':
        return 'ចេញតាមផ្លូវតភ្ជាប់$onto';
      case 'fork':
        return 'ទៅខាង$sideត្រង់ចំណុចបំបែកផ្លូវ';
      case 'roundabout':
      case 'rotary':
      case 'roundabout turn':
        return exit != null
            ? 'នៅរង្វង់មូល ចេញតាមផ្លូវចេញទី $exit$onto'
            : 'ចូលរង្វង់មូល';
      default:
        return 'បន្តទៅមុខ$onto';
    }
  }

  /// English instruction (kept for reference / fallback).
  String get instructionEn {
    final onto = name.isEmpty ? '' : ' onto $name';
    final dir = modifier ?? '';
    switch (type) {
      case 'depart':
        return name.isEmpty ? 'Head out' : 'Head out on $name';
      case 'arrive':
        return 'You have arrived';
      case 'turn':
      case 'end of road':
        return dir == 'straight' || dir.isEmpty
            ? 'Continue straight$onto'
            : dir == 'uturn'
            ? 'Make a U-turn'
            : 'Turn $dir$onto';
      case 'continue':
        return dir == 'straight' || dir.isEmpty
            ? 'Continue straight$onto'
            : 'Continue $dir$onto';
      case 'new name':
        return 'Continue$onto';
      case 'merge':
        return 'Merge $dir$onto';
      case 'on ramp':
      case 'off ramp':
        return 'Take the ramp$onto';
      case 'fork':
        return 'Keep $dir at the fork';
      case 'roundabout':
      case 'rotary':
      case 'roundabout turn':
        return exit != null
            ? 'At the roundabout take exit $exit$onto'
            : 'Enter the roundabout';
      default:
        return 'Continue$onto';
    }
  }

  IconData get icon {
    if (type == 'arrive') return Icons.flag;
    if (type == 'roundabout' || type == 'rotary' || type == 'roundabout turn') {
      return Icons.roundabout_left;
    }
    switch (modifier) {
      case 'left':
        return Icons.turn_left;
      case 'right':
        return Icons.turn_right;
      case 'slight left':
        return Icons.turn_slight_left;
      case 'slight right':
        return Icons.turn_slight_right;
      case 'sharp left':
        return Icons.turn_sharp_left;
      case 'sharp right':
        return Icons.turn_sharp_right;
      case 'uturn':
        return Icons.u_turn_left;
      default:
        return Icons.straight;
    }
  }
}

class RouteInfo {
  RouteInfo(
    this.points,
    this.distanceM,
    this.durationS, [
    this.steps = const [],
  ]) : cum = _cumulative(points);

  final List<LatLng> points;
  final double distanceM, durationS;
  final List<RouteStep> steps;

  /// cum[i] = metres along the route from points[0] to points[i].
  final List<double> cum;

  static double _hav(LatLng a, LatLng b) {
    const r = 6371000.0;
    final dLat = (b.latitude - a.latitude) * pi / 180;
    final dLng = (b.longitude - a.longitude) * pi / 180;
    final h =
        pow(sin(dLat / 2), 2) +
        cos(a.latitude * pi / 180) *
            cos(b.latitude * pi / 180) *
            pow(sin(dLng / 2), 2);
    return 2 * r * asin(sqrt(h));
  }

  static List<double> _cumulative(List<LatLng> p) {
    final out = List<double>.filled(p.length, 0);
    for (var i = 1; i < p.length; i++) {
      out[i] = out[i - 1] + _hav(p[i - 1], p[i]);
    }
    return out;
  }

  String get distanceText => DistanceUtil.format(distanceM);

  String get durationText {
    final m = (durationS / 60).round();
    return m >= 60 ? '${m ~/ 60} h ${m % 60} min' : '$m min';
  }
}

class RoutingService {
  // Public demo servers: fine for development. For production run your own
  // OSRM / Valhalla / OpenRouteService instance.
  static const _carBase = 'https://router.project-osrm.org/route/v1/driving';
  // FOSSGIS serves a real foot profile (the URL profile segment is ignored).
  static const _footBase =
      'https://routing.openstreetmap.de/routed-foot/route/v1/driving';

  /// Motorbikes use the car network but are usually a bit quicker in city
  /// traffic. Tune this factor to taste.
  static const _motorbikeFactor = 0.85;

  /// Max routes shown in the route picker (best first).
  static const maxRoutes = 3;

  /// Best route only (used for live re-routing).
  static Future<RouteInfo> fetch(
    LatLng from,
    LatLng to, {
    TravelMode mode = .drive,
  }) async => (await _request(from, to, mode, false)).first;

  /// Best route + alternatives (index 0 = recommended).
  static Future<List<RouteInfo>> fetchAll(
    LatLng from,
    LatLng to, {
    TravelMode mode = .drive,
  }) => _request(from, to, mode, true);

  static Future<List<RouteInfo>> _request(
    LatLng from,
    LatLng to,
    TravelMode mode,
    bool alternatives,
  ) async {
    final base = mode == .walk ? _footBase : _carBase;
    final factor = mode == .motorbike ? _motorbikeFactor : 1.0;

    final url =
        '$base/${from.longitude},${from.latitude};'
        '${to.longitude},${to.latitude}'
        '?overview=full&geometries=geojson&steps=true'
        '&alternatives=${alternatives ? 'true' : 'false'}';
    final res = await Dio().get(url).timeout(const Duration(seconds: 12));
    if (res.data['code'] != 'Ok') throw Exception('No route found');

    final out = <RouteInfo>[];
    for (final r in (res.data['routes'] as List).take(maxRoutes)) {
      out.add(_parse(r as Map, factor));
    }
    if (out.isEmpty) throw Exception('No route found');
    return out;
  }

  static RouteInfo _parse(Map r, double factor) {
    final pts = (r['geometry']['coordinates'] as List)
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();

    // Steps: snap each maneuver to a point index, moving forward only so a
    // route that passes the same spot twice maps correctly.
    final steps = <RouteStep>[];
    var from0 = 0;
    for (final leg in (r['legs'] as List)) {
      for (final s in (leg['steps'] as List)) {
        final man = s['maneuver'] as Map;
        final loc = man['location'] as List;
        final ll = LatLng(
          (loc[1] as num).toDouble(),
          (loc[0] as num).toDouble(),
        );

        var bi = from0;
        var bd = double.infinity;
        for (var i = from0; i < pts.length; i++) {
          final d = RouteInfo._hav(ll, pts[i]);
          if (d < bd) {
            bd = d;
            bi = i;
          }
        }
        from0 = bi;

        steps.add(
          RouteStep(
            type: man['type'] as String,
            modifier: man['modifier'] as String?,
            name: (s['name'] as String?) ?? '',
            distanceM: (s['distance'] as num).toDouble(),
            durationS: (s['duration'] as num).toDouble() * factor,
            location: ll,
            pointIndex: bi,
            exit: (man['exit'] as num?)?.toInt(),
          ),
        );
      }
    }

    return RouteInfo(
      pts,
      (r['distance'] as num).toDouble(),
      (r['duration'] as num).toDouble() * factor,
      steps,
    );
  }
}
