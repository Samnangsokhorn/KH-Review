import '../map.dart';

/// A GPS fix projected onto the route line (the nearest point ON the road).
class RouteSnap {
  const RouteSnap(this.point, this.segment, this.offsetM);

  /// Nearest point on the route. Always lies on the road.
  final LatLng point;

  /// The point lies between route.points[segment] and route.points[segment + 1].
  final int segment;

  /// Distance from the raw GPS fix to [point], in metres.
  final double offsetM;

  /// First route vertex that is still ahead of the user.
  int get nextVertex => segment + 1;

  /// Metres along the route from [point] to route.points[vertex].
  double metresTo(RouteInfo r, int vertex) {
    final n = min(nextVertex, r.points.length - 1);
    final v = vertex.clamp(n, r.points.length - 1).toInt();
    return GeoUtil.dist(point, r.points[n]) + (r.cum[v] - r.cum[n]);
  }

  /// Projects [p] onto [r]. Pass the previous result's [segment] as [from] so
  /// the search only moves forward, and only the next [lookAheadM] metres are
  /// searched, so a loop or an overlapping road can't hijack the snap.
  static RouteSnap? project(
    LatLng p,
    RouteInfo r, {
    int from = 0,
    double lookAheadM = 1500,
  }) {
    final pts = r.points;
    if (pts.length < 2) return null;
    final start = from.clamp(0, pts.length - 2).toInt();

    const mLat = 111320.0;
    final mLng = 111320.0 * cos(p.latitude * pi / 180);

    var bestD = double.infinity, bestT = 0.0;
    var bestI = start;
    for (var i = start; i < pts.length - 1; i++) {
      if (r.cum[i] - r.cum[start] > lookAheadM) break;

      // local metres, with the GPS fix at the origin
      final ax = (pts[i].longitude - p.longitude) * mLng;
      final ay = (pts[i].latitude - p.latitude) * mLat;
      final bx = (pts[i + 1].longitude - p.longitude) * mLng;
      final by = (pts[i + 1].latitude - p.latitude) * mLat;

      final dx = bx - ax, dy = by - ay;
      final len2 = dx * dx + dy * dy;
      final t = len2 == 0
          ? 0.0
          : ((-ax * dx - ay * dy) / len2).clamp(0.0, 1.0).toDouble();
      final cx = ax + t * dx, cy = ay + t * dy;
      final d = sqrt(cx * cx + cy * cy);
      if (d < bestD) {
        bestD = d;
        bestI = i;
        bestT = t;
      }
    }

    final a = pts[bestI], b = pts[bestI + 1];
    return RouteSnap(
      LatLng(
        a.latitude + (b.latitude - a.latitude) * bestT,
        a.longitude + (b.longitude - a.longitude) * bestT,
      ),
      bestI,
      bestD,
    );
  }
}
