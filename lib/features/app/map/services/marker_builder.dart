import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import '../map.dart';

/// Draws map markers.
///
/// - [build]     : "photo pin" (rounded photo + tail + category badge)
/// - [buildIcon] : "icon pin"  (round pin with only the category icon)
///
/// Both render at [scale]x, so use iconSize = 1 / scale on the map layer.
/// The tail tip is at the bottom center of each image, so anchor them with
/// `iconAnchor: 'bottom'`.
class MarkerBuilder {
  static const double scale = 2; // render at 2x, use iconSize = 1 / scale

  // Photo pin size.
  static const double w = 130, h = 148, box = 120;

  // Icon pin size. Raise ik to make the whole icon pin bigger.
  static const double ik = 1.35;
  static const double iw = 56 * ik, ih = 68 * ik;

  /// Tint monochrome PNG icons (white on the colored badge).
  /// Set to false if your category icons are full-color.
  static const bool tintIcon = true;

  static final _dio = Dio();
  static final _photoCache = <String, Future<Uint8List?>>{};

  /// Warm the cache for a place photo and (optionally) its category icon.
  static Future<void> preCache(String? photoUrl, [String? iconUrl]) async {
    await Future.wait([_download(photoUrl), _download(iconUrl)]);
  }

  static Future<Uint8List?> _download(String? url) async {
    if (url == null || url.isEmpty) return null;
    final bytes = await _photoCache.putIfAbsent(url, () => _fetch(url));
    if (bytes == null) _photoCache.remove(url); // failed: retry next time
    return bytes;
  }

  static Future<Uint8List?> _fetch(String url) async {
    try {
      final r = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final data = r.data;
      return (r.statusCode == 200 && data != null && data.isNotEmpty)
          ? Uint8List.fromList(data)
          : null;
    } catch (_) {
      return null;
    }
  }

  /// Download + decode a raster image (PNG/JPEG/WebP/GIF). SVG is not supported.
  static Future<ui.Image?> _decode(String? url, {int? targetWidth}) async {
    final bytes = await _download(url);
    if (bytes == null) return null;
    try {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
      );
      return (await codec.getNextFrame()).image;
    } catch (_) {
      // Corrupt or unsupported format (e.g. SVG). Don't keep the bad bytes.
      _photoCache.remove(url);
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // State 2: photo pin
  // ---------------------------------------------------------------------------
  static Future<Uint8List> build(MlPlaceModel p, bool isSelected) async {
    // Load photo and category icon in parallel.
    final results = await Future.wait([
      _decode(p.imageUrl, targetWidth: 200),
      _decode(
        'https://khreivew.sgp1.digitaloceanspaces.com/setup/category/2026/07/small-636-1783651005413.png',
        targetWidth: 64,
      ),
    ]);
    final ui.Image? photo = results[0];
    final ui.Image? icon = results[1];

    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..scale(scale);
    final white = Paint()
      ..color = isSelected ? AppColors.blue : AppColors.white;

    final outer = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5, 12, box, box),
      const Radius.circular(14),
    );
    final tail = Path()
      ..moveTo(w / 2 - 10, 12 + box - 1)
      ..lineTo(w / 2, h - 2)
      ..lineTo(w / 2 + 10, 12 + box - 1)
      ..close();

    c.drawShadow(
      Path()
        ..addRRect(outer)
        ..addPath(tail, Offset.zero),
      Colors.black,
      3,
      true,
    );
    c.drawPath(tail, white);
    c.drawRRect(outer, white);

    final inner = outer.deflate(4);
    c.save();
    c.clipRRect(inner);

    if (photo != null) {
      paintImage(
        canvas: c,
        rect: inner.outerRect,
        image: photo,
        fit: BoxFit.cover,
      );
    } else {
      c.drawRect(
        inner.outerRect,
        Paint()..color = p.category.color.withValues(alpha: .25),
      );
      _categoryIcon(
        c,
        networkIcon: icon,
        fallback: p.category.icon,
        center: inner.center,
        size: 40,
        color: p.category.color,
      );
    }
    c.restore();

    const badge = Offset(22, 22);
    c.drawCircle(badge, 23, white);
    c.drawCircle(badge, 20, Paint()..color = p.category.color);
    _categoryIcon(
      c,
      networkIcon: icon,
      fallback: p.category.icon,
      center: badge,
      size: 23,
      color: Colors.white,
    );

    return _toPng(rec, w, h);
  }

  // ---------------------------------------------------------------------------
  // State 3: icon pin (category icon only, no photo)
  // ---------------------------------------------------------------------------
  static Future<Uint8List> buildIcon(MlPlaceModel p, bool isSelected) async {
    final icon = await _decode(
      'https://khreivew.sgp1.digitaloceanspaces.com/setup/category/2026/07/small-636-1783651005413.png',
      targetWidth: 64,
    );

    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..scale(scale);
    final ring = Paint()..color = isSelected ? AppColors.blue : Colors.white;

    const center = Offset(iw / 2, 30 * ik);
    const outerR = 26.0 * ik; // white / blue ring
    const innerR = 22.0 * ik; // colored fill

    final tail = Path()
      ..moveTo(iw / 2 - 9 * ik, 52 * ik)
      ..lineTo(iw / 2, ih - 2)
      ..lineTo(iw / 2 + 9 * ik, 52 * ik)
      ..close();

    c.drawShadow(
      Path()
        ..addOval(Rect.fromCircle(center: center, radius: outerR))
        ..addPath(tail, Offset.zero),
      Colors.black,
      3,
      true,
    );
    c.drawPath(tail, ring);
    c.drawCircle(center, outerR, ring);
    c.drawCircle(center, innerR, Paint()..color = p.category.color);

    _categoryIcon(
      c,
      networkIcon: icon,
      fallback: p.category.icon,
      center: center,
      size: 28 * ik,
      color: Colors.white,
    );

    return _toPng(rec, iw, ih);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  static Future<Uint8List> _toPng(
    ui.PictureRecorder rec,
    double width,
    double height,
  ) async {
    final img = await rec.endRecording().toImage(
      (width * scale).round(),
      (height * scale).round(),
    );
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  /// Draws the network icon if available, otherwise the IconData fallback.
  static void _categoryIcon(
    Canvas c, {
    required ui.Image? networkIcon,
    required IconData fallback,
    required Offset center,
    required double size,
    required Color color,
  }) {
    if (networkIcon != null) {
      paintImage(
        canvas: c,
        rect: Rect.fromCenter(center: center, width: size, height: size),
        image: networkIcon,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        colorFilter: tintIcon ? ColorFilter.mode(color, BlendMode.srcIn) : null,
      );
    } else {
      _icon(c, fallback, center, size, color);
    }
  }

  static void _icon(
    Canvas c,
    IconData icon,
    Offset center,
    double size,
    Color color,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  static Future<Uint8List> buildUserNavigationArrow() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawCircle(
      const Offset(60, 60),
      47,
      Paint()..color = const Color(0x201A73E8),
    );
    final arrow = Path()
      ..moveTo(60, 20)
      ..lineTo(90, 94)
      ..lineTo(60, 79)
      ..lineTo(30, 94)
      ..close();
    canvas.drawShadow(arrow, Colors.black, 5, false);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(arrow, Paint()..color = const Color(0xFF1A73E8));
    final picture = recorder.endRecording();
    final image = await picture.toImage(120, 120);
    try {
      final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  static Future<Uint8List> buildArrowInRouteLine() async {
    const s = 64.0;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec, const Rect.fromLTWH(0, 0, s, s));
    final path = Path()
      ..moveTo(s * 0.30, s * 0.18)
      ..lineTo(s * 0.70, s * 0.50)
      ..lineTo(s * 0.30, s * 0.82);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final img = await rec.endRecording().toImage(s.toInt(), s.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}
