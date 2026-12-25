mixin DistanceUtil {
  //  120m, 25km
  static String format(num meters) {
    if (meters < 1000) {
      return '${meters.round()}m';
    }

    final km = meters / 1000;

    // Remove trailing .0 (e.g. 4km instead of 4.0km)
    if (km == km.roundToDouble()) {
      return '${km.round()}km';
    }

    return '${km.toStringAsFixed(1)}km';
  }
}
