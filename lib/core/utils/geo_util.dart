import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

class GeoUtil {
  static bool inBounds(LatLngBounds b, LatLng l) =>
      l.latitude >= b.southwest.latitude &&
      l.latitude <= b.northeast.latitude &&
      l.longitude >= b.southwest.longitude &&
      l.longitude <= b.northeast.longitude;

  static double dist(LatLng a, LatLng b) => Geolocator.distanceBetween(
    a.latitude,
    a.longitude,
    b.latitude,
    b.longitude,
  );

  static LatLngBounds bounds(List<LatLng> pts) {
    var s = pts.first.latitude, n = s, w = pts.first.longitude, e = w;
    for (final p in pts) {
      s = min(s, p.latitude);
      n = max(n, p.latitude);
      w = min(w, p.longitude);
      e = max(e, p.longitude);
    }
    return LatLngBounds(southwest: LatLng(s, w), northeast: LatLng(n, e));
  }

  static double bearingBetween(LatLng a, LatLng b) {
    final lat1 = a.latitude * pi / 180, lat2 = b.latitude * pi / 180;
    final dLng = (b.longitude - a.longitude) * pi / 180;
    final y = sin(dLng) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLng);
    return (atan2(y, x) * 180 / pi + 360) % 360;
  }
}
