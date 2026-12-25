import '../map.dart';

class MlMapController extends GetxController {
  static const _placesSrc = 'places', _dot = 'places-dot', _pin = 'places-pin';

  static const _routeSrc = 'route', _routeLine = 'route-line';

  static const _altSrc = 'route-alt', _altLayer = 'route-alt-line';

  // Dotted "GPS dot -> road" link + white dot where it meets the route.
  static const _linkSrc = 'route-link',
      _linkLine = 'route-link-line',
      _linkDot = 'route-link-dot';
  static const List<Object> _isLine = [
    '==',
    ['geometry-type'],
    'LineString',
  ];
  static const List<Object> _isPoint = [
    '==',
    ['geometry-type'],
    'Point',
  ];

  /// Live guidance: within this many metres of the route the arrow (and the
  /// camera) sit ON the road; further away the raw GPS fix is shown and linked
  /// to the road with the dotted line.
  static const _snapPuckM = 20.0;

  static const _trafficSrc = 'traffic',
      _trafficLayer = 'traffic-layer',
      _bldg = 'buildings-3d';

  static const _navSrc = 'navigation-source',
      _navLayer = 'navigation-layer',
      _navImage = 'navigation-arrow';

  static const _arrowImg = 'route-arrow', _routeArrows = 'route-arrows';

  MapLibreMapController? mapController;
  static const initialCamera = CameraPosition(
    target: LatLng(11.5762158, 104.9219939),
    zoom: 13,
  );
  RxDouble zoom = 13.0.obs;
  double _bearing = 0.0;
  static const _imageZoom = 14.0;

  // ── tap tuning ──
  static const _tapExact = 12.0; // first query: what is right under the finger
  static const _tapForgiving = 44.0; // second query: finger-sized target
  static const _pinPad = 6.0; // extra slop around a pin in the geometric test
  static const _dotRadius = 22.0; // tap radius of a dot (logical px)
  static const _routeTapSize = 40.0; // finger-sized rect to hit a route line

  final places = samplePlaces;
  late final _byId = {for (final p in places) p.id: p};

  // UI state
  final styleIndex = 0.obs;
  final isDark = false.obs, is3D = false.obs, showTraffic = false.obs;
  final selected = Rxn<MlPlaceModel>();

  final route = Rxn<RouteInfo>();
  final currentStep = 0.obs; // index of the step we're driving on
  final distToNext = 0.0.obs; // metres to the next maneuver
  final loadingRoute = false.obs;
  final visiblePlaces =
      <MlPlaceModel>[].obs; // places in view: drives markers AND cards

  LatLng? _navPosition;
  Uint8List? _navImageBytes;
  int _navSession = 0;

  // ── LIVE guidance state (only meaningful while mode == live) ──
  /// true: camera follows the user. Turns false when the user pans the map
  /// by hand; the location button (goToMyLocation) turns it back on.
  final followUser = true.obs;
  DateTime _camCmdAt = DateTime.fromMillisecondsSinceEpoch(0);
  static const _camGraceMs = 1200;
  final liveRemainingM = 0.0.obs; // metres left on the route
  final liveRemainingS = 0.0.obs; // seconds left (scaled from the route time)
  int _seg =
      0; // last snapped route segment (the snap search only moves forward)

  // ── DIRECTION (preview) state ──
  final travelMode = TravelMode.drive.obs;
  final reversed = false.obs; // false: me -> place, true: place -> me
  final routeError = RxnString();
  final routes = <RouteInfo>[].obs; // best + alternatives (0 = recommended)
  final selectedRoute = 0.obs; // index into [routes]
  List<(int, List<LatLng>)> _altPts =
      const []; // (route index, points) of unselected routes
  int _routeReq = 0; // drops stale responses when tabs change quickly
  LatLng? _myLatLng; // cached position for the current directions session

  List<LatLng> _routePts =
      const []; // what is currently drawn, survives style swaps
  List<List<LatLng>> _linkPts =
      const []; // dotted links [gpsPoint, roadPoint], survive style swaps

  // ───────────── marker image cache + scale animation state ─────────────
  final _images = <String>{}; // image ids that really are in the style
  final _building = <String, Future<void>>{}; // in-flight builds (deduped)
  int _styleGen = 0; // bumps on every style (re)load
  final _scale = <String, double>{}; // current animated scale per place id
  final _tweens = <String, MyTween>{};
  Timer? _animTimer;
  bool _tickBusy = false;

  StyleDef get style {
    final o = mapStyles[styleIndex.value];
    return isDark.value ? o.dark : o.light;
  }

  /// The maneuver we're driving toward (start of the following step).
  RouteStep? get upcomingStep {
    final r = route.value;
    if (r == null || r.steps.isEmpty) return null;
    final i = currentStep.value + 1;
    return i < r.steps.length ? r.steps[i] : r.steps.last;
  }

  bool _styleReady = false, _resync = false;
  RxBool syncing = false.obs;
  List<MlPlaceModel> _shown = [];
  StreamSubscription<Position>? _posSub;
  DateTime _lastReroute = DateTime.fromMillisecondsSinceEpoch(0);

  final sheetController = DraggableScrollableController();
  final Rx<MapMode> _mode = MapMode.explore.obs;
  MapMode get mode => _mode.value;

  /// Directions panel or live guidance is showing (map is locked, only the
  /// destination pin is drawn).
  bool get isRouting => mode == .direction || mode == .live;
  bool get isLive => mode == .live;
  bool get isDirection => mode == .direction;
  RxBool toggleAction = true.obs;

  Uint8List? _arrowBytes; // build once, re-upload after every style swap

  final baseController = Get.find<BaseController>(
    tag: AuthenticationService.instance.currentSessionTag,
  );

  @override
  void onInit() {
    sheetController.addListener(_sheetListener);
    super.onInit();
  }

  @override
  void onClose() {
    _navSession++;
    _posSub?.cancel();
    _animTimer?.cancel();
    sheetController.removeListener(_sheetListener);
    sheetController.dispose();
    super.onClose();
  }

  void _sheetListener() {
    final temp = sheetController.size >= 0.85;
    if (temp != toggleAction.value) {
      toggleAction.value = temp;
    }
  }

  void onMapCreated(MapLibreMapController c) {
    mapController = c;
  }

  /// Called on first load AND after every style change (style swaps wipe layers/images).
  Future<void> onStyleLoaded() async {
    final m = mapController!;
    _styleReady = false; // new style => old sources/layers/images are gone
    _styleGen++; // in-flight builds from the old style must not upload
    _images.clear(); // style swap wipes images, so rebuild them
    _building.clear();
    await m.addGeoJsonSource(_placesSrc, _placesJson());
    await m.addGeoJsonSource(_altSrc, _altJson(_altPts));
    await m.addGeoJsonSource(_routeSrc, _routeJson(_routePts));
    await m.addGeoJsonSource(_linkSrc, _linkJson());

    await m.addLineLayer(
      _altSrc,
      _altLayer,
      const LineLayerProperties(
        lineOpacity: 0.3,
        lineColor: '#1A73E8',
        lineWidth: 10,
        lineCap: 'round',
        lineJoin: 'round',
      ),
      enableInteraction: false,
    );

    await m.addLineLayer(
      _routeSrc,
      _routeLine,
      const LineLayerProperties(
        lineColor: '#1A73E8',
        lineWidth: 10,
        lineCap: 'round',
        lineJoin: 'round',
      ),
      enableInteraction: false,
    );

    // ── direction arrows ──
    _arrowBytes ??= await MarkerBuilder.buildArrowInRouteLine();

    await m.addImage(_arrowImg, _arrowBytes!);

    await m.addSymbolLayer(
      _routeSrc, // same source as the chosen route, so no arrows on alternatives
      _routeArrows,
      const SymbolLayerProperties(
        symbolPlacement: 'line',
        symbolSpacing: 40, // px between arrows
        iconImage: _arrowImg,
        iconSize: 0.35,
        iconRotationAlignment: 'map',
        iconPitchAlignment:
            'map', // lie flat on the road when the map is tilted
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      enableInteraction: false,
    );

    // ── dotted link from the GPS dot to the road ──
    await m.addLineLayer(
      _linkSrc,
      _linkLine,
      const LineLayerProperties(
        lineColor: '#5F6368',
        lineWidth: 3,
        lineCap: 'round',
        lineJoin: 'round',
        lineDasharray: [0.1, 2], // tiny dash + round cap = dots
      ),
      filter: _isLine,
      enableInteraction: false,
    );
    await m.addCircleLayer(
      _linkSrc,
      _linkDot,
      const CircleLayerProperties(
        circleColor: '#ffffff',
        circleRadius: 5,
        circleStrokeColor: '#202124',
        circleStrokeWidth: 2,
      ),
      filter: _isPoint,
      enableInteraction: false,
    );

    // After the route layers exist, so they can sit below them.
    if (is3D.value) await _add3D();
    if (showTraffic.value) await _addTraffic();

    await m.addCircleLayer(
      _placesSrc,
      _dot,
      const CircleLayerProperties(
        circleColor: ['get', 'color'],
        circleRadius: 4,
        circleStrokeColor: '#ffffff',
        circleStrokeWidth: 1.5,
      ),
      filter: [
        '!=',
        ['get', 'loaded'],
        true,
      ],
      enableInteraction: false,
    );
    await m.addSymbolLayer(
      _placesSrc,
      _pin,
      const SymbolLayerProperties(
        iconImage: ['get', 'imageId'],
        iconSize: ['get', 'size'], // per-feature => animatable
        iconAnchor: 'bottom', // both pin images have the tail tip at bottom
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      filter: [
        '==',
        ['get', 'loaded'],
        true,
      ],
      enableInteraction: false,
    );
    await _addNavigationLayer();
    _styleReady = true;
    await _setSource(_navSrc, _navigationJson());
    await _syncMarkers();
  }

  void onCameraMove(CameraPosition cp) {
    zoom.value = cp.zoom;
    // A camera move we did NOT command while following = the user panned.
    if (isLive &&
        followUser.value &&
        DateTime.now().difference(_camCmdAt).inMilliseconds > _camGraceMs) {
      followUser.value = false;
    }
  }

  Future<void> onCameraIdle() async {
    await _syncMarkers();
  }

  /// Navigation camera: close, tilted, heading along the route.
  Future<void> _followCamera(LatLng target) {
    _camCmdAt = DateTime.now(); // so onCameraMove ignores our own movement
    return mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: 17, tilt: 60, bearing: _bearing),
      ),
    );
  }

  Future<void> _addNavigationLayer() async {
    final m = mapController!;
    _navImageBytes ??= await MarkerBuilder.buildUserNavigationArrow();
    await m.addImage(_navImage, _navImageBytes!);
    await m.addGeoJsonSource(_navSrc, _navigationJson());
    await m.addSymbolLayer(
      _navSrc,
      _navLayer,
      const SymbolLayerProperties(
        iconImage: _navImage,
        iconSize: 1.0,
        iconAnchor: 'center',
        iconRotate: ['get', 'bearing'],
        iconRotationAlignment: 'map',
        iconPitchAlignment: 'viewport',
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      enableInteraction: false,
    );
  }

  Future<void> _updateNavigationMarker(LatLng position) async {
    if (!isLive) return;
    _navPosition = position;
    await _setSource(_navSrc, _navigationJson());
  }

  Future<void> _clearNavigationMarker() async {
    _navPosition = null;
    await _setSource(_navSrc, _navigationJson());
  }

  void _updateBearing(Position p) {
    final minSpeed = travelMode.value == TravelMode.walk ? 0.5 : 1.0;
    if (!p.heading.isFinite ||
        p.heading < 0 ||
        p.heading >= 360 ||
        !p.speed.isFinite ||
        p.speed < minSpeed) {
      return;
    }

    final delta = ((p.heading - _bearing + 540) % 360) - 180;
    _bearing = (_bearing + delta * 0.35 + 360) % 360;
  }

  // ───────────── scale animation ─────────────
  void _animateScale(
    String id,
    double from,
    double to, {
    int ms = 300,
    Curve curve = Curves.easeOutBack,
  }) {
    _scale[id] = from;
    _tweens[id] = MyTween(from, to, ms, curve);
    _animTimer ??= Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _tick(),
    );
  }

  Future<void> _tick() async {
    if (_tickBusy) return; // skip frame if the previous setSource is running
    _tickBusy = true;
    try {
      _tweens.removeWhere((id, t) {
        final k = (t.sw.elapsedMilliseconds / t.ms).clamp(0.0, 1.0);
        _scale[id] = t.from + (t.to - t.from) * t.curve.transform(k);
        if (k >= 1) {
          if (t.to == 1.0) _scale.remove(id);
          return true;
        }
        return false;
      });
      await _setSource(_placesSrc, _placesJson());
    } finally {
      _tickBusy = false;
      if (_tweens.isEmpty) {
        _animTimer?.cancel();
        _animTimer = null;
      }
    }
  }

  // ───────────── marker state + images ─────────────
  /// Which of the 3 looks this place SHOULD have at the current zoom.
  MarkerState _stateOf(MlPlaceModel p) {
    if (selected.value?.id == p.id) return .photo;
    if (!isLevelReached(p.category) || zoom.value <= 8) return .dot;
    return zoom.value >= _imageZoom ? .photo : .icon;
  }

  // Image ids. Icon pins are per CATEGORY (shared by all places of a category).
  String _photoKey(MlPlaceModel p, bool sel) =>
      sel ? 'pm_${p.id}_sel' : 'pm_${p.id}';

  String _iconKey(MlPlaceModel p) => 'pc_${p.category.name}';

  bool _isIconImage(String img) => img.startsWith('pc_');

  /// The image that can really be drawn for this place right now, or null
  /// (=> plain dot). Single source of truth for rendering AND hit testing, so
  /// what the user sees is exactly what a tap can hit.
  ///
  /// If the wanted image is still building, it falls back to the next best
  /// one that is ready (selected -> photo -> icon), so a marker never blinks
  /// back to a dot while its image loads.
  String? _pinImage(MlPlaceModel p) {
    final state = _stateOf(p);
    if (state == .dot) return null;
    final isSel = selected.value?.id == p.id;
    final candidates = <String>[
      if (isSel) _photoKey(p, true),
      if (state == .photo) _photoKey(p, false),
      _iconKey(p),
    ];
    for (final k in candidates) {
      if (_images.contains(k)) return k;
    }
    return null;
  }

  /// Build + upload one marker image. Deduped, and a key is only marked as
  /// available AFTER it is really in the style (no blank pins).
  Future<void> _ensure(String key, Future<Uint8List> Function() build) {
    if (_images.contains(key)) return Future.value();
    final gen = _styleGen;
    final bk = '$gen|$key';
    return _building[bk] ??= _upload(key, build, gen, bk);
  }

  Future<void> _upload(
    String key,
    Future<Uint8List> Function() build,
    int gen,
    String bk,
  ) async {
    try {
      final bytes = await build();
      if (gen != _styleGen || !_styleReady) return; // style swapped meanwhile
      await mapController?.addImage(key, bytes);
      _images.add(key);
    } catch (_) {
      // failed: stays a dot, retried on the next sync/select
    } finally {
      _building.remove(bk);
    }
  }

  Future<void> _ensurePhoto(MlPlaceModel p, bool isSel) =>
      _ensure(_photoKey(p, isSel), () => MarkerBuilder.build(p, isSel));

  Future<void> _ensureIcon(MlPlaceModel p) =>
      _ensure(_iconKey(p), () => MarkerBuilder.buildIcon(p, false));

  /// Send the current marker state to the map right now (no awaiting).
  void _pushNow() => unawaited(_setSource(_placesSrc, _placesJson()));

  /// Safe GeoJSON update: no-op while the style is reloading.
  Future<void> _setSource(String id, Map<String, dynamic> data) async {
    if (!_styleReady) return;
    try {
      await mapController?.setGeoJsonSource(id, data);
    } catch (_) {}
  }

  /// Only places inside the viewport are rendered. The look depends on zoom:
  /// dot -> icon pin -> photo pin. The selected place is always a photo pin.
  Future<void> _syncMarkers() async {
    if (!_styleReady) return; // style not loaded yet: sources don't exist
    if (syncing.value) {
      _resync = true;
      return;
    } // coalesce overlapping calls
    syncing.value = true;
    try {
      do {
        _resync = false;
        await _doSync();
      } while (_resync && _styleReady);
    } catch (_) {
      // style changed mid-sync; the next onStyleLoaded will resync
    } finally {
      syncing.value = false;
    }
  }

  Future<void> _doSync() async {
    final m = mapController;
    if (m == null || m.cameraPosition == null) return;
    zoom.value = m.cameraPosition!.zoom; // keep zoom fresh

    final b = await m.getVisibleRegion();
    final sel = selected.value;

    final visible = places.where((p) {
      if (isRouting) {
        return p.id == sel?.id;
      }
      return GeoUtil.inBounds(b, p.latLng);
    }).toList()..sort((x, y) => x.lng.compareTo(y.lng));

    visiblePlaces.assignAll(visible);

    _shown = visible;

    // Build what each place needs for its current state, and pre-download
    // the rest so the next zoom level appears instantly.

    const icon =
        'https://khreivew.sgp1.digitaloceanspaces.com/setup/category/2026/07/small-636-1783651005413.png';

    final jobs = <Future<void>>[];
    for (final p in visible) {
      switch (_stateOf(p)) {
        case .photo:
          jobs.add(_ensurePhoto(p, false));
          jobs.add(_ensureIcon(p)); // stand-in while the photo pin builds
        case .icon:
          jobs.add(_ensureIcon(p));
          jobs.add(MarkerBuilder.preCache(p.imageUrl, icon));
        case .dot:
          jobs.add(MarkerBuilder.preCache(p.imageUrl, icon));
      }
    }
    if (sel != null) {
      // selected look + normal look (so it can reset when deselected)
      jobs.add(_ensurePhoto(sel, true));
      jobs.add(_ensurePhoto(sel, false));
      jobs.add(_ensureIcon(sel));
    }
    await Future.wait(jobs);

    await _setSource(_placesSrc, _placesJson());
  }

  // ───────────── tap handling ─────────────
  /// Tap on a dot OR a pin (icon / photo) selects that place. Order of attempts:
  /// 1) instant pure-Dart test (upright camera only, no platform round trip);
  /// 2) renderer query, tight rect first, so overlapping pins resolve to the
  ///    one under the finger;
  /// 3) renderer query, finger-sized rect, for near misses.
  /// A tap on nothing deselects (only when not navigating).
  Future<void> onMapClick(Point<double> pt, LatLng ll) async {
    // Directions open: the map only lets the user pick an alternative route.
    if (isRouting) {
      await _pickRouteOnMap(pt);
      return;
    }

    MlPlaceModel? hit = _upright ? _hitTest(ll) : null;
    hit ??= await _queryHit(pt, _tapExact);
    hit ??= await _queryHit(pt, _tapForgiving);

    if (hit != null) {
      await selectPlace(hit);
    } else {
      openExplore();
      await deselectPlace();
    }
  }

  /// Ask the renderer what is inside a finger-sized rect around the tap.
  /// Results come back topmost first, so the first known place wins.
  Future<MlPlaceModel?> _queryHit(Point<double> pt, double size) async {
    try {
      final hits = await mapController!.queryRenderedFeaturesInRect(
        Rect.fromCenter(center: Offset(pt.x, pt.y), width: size, height: size),
        [_dot, _pin],
        null,
      );
      for (final h in hits) {
        final props = (h as Map)['properties'] as Map?;
        final place = _byId[props?['id']?.toString()];
        if (place != null) return place;
      }
    } catch (_) {
      /* renderer query failed: caller falls through */
    }
    return null;
  }

  /// Convert the tap into screen-pixel offsets from each place's anchor and test
  /// it against what is drawn: pin = box above the anchor (photo pin and icon
  /// pin have different sizes, and both grow with their animated scale),
  /// dot = circle. Nearest to the pin's centre wins.
  MlPlaceModel? _hitTest(LatLng tap) {
    final z = mapController?.cameraPosition?.zoom;
    if (z == null) return null;
    MlPlaceModel? best;
    var bestScore = double.infinity;
    for (final p in visiblePlaces) {
      final cosLat = cos(p.lat * pi / 180);
      final mpp =
          40075016.686 * cosLat / (512 * pow(2, z)); // metres per logical px
      final dx = (tap.longitude - p.lng) * 111320 * cosLat / mpp;
      final dy = (tap.latitude - p.lat) * 111320 / mpp; // > 0: above the anchor

      final img = _pinImage(p); // exactly what is drawn right now
      final isPin = img != null;
      final iconPin = isPin && _isIconImage(img);

      final s = _scale[p.id] ?? 1.0;
      final halfW = (iconPin ? MarkerBuilder.iw : MarkerBuilder.w) / 2 * s;
      final h = (iconPin ? MarkerBuilder.ih : MarkerBuilder.h) * s;

      final inside = isPin
          ? dx.abs() <= halfW + _pinPad && dy >= -_pinPad && dy <= h + _pinPad
          : dx * dx + dy * dy <= _dotRadius * _dotRadius;
      if (!inside) continue;

      final score = isPin
          ? sqrt(dx * dx + (dy - h / 2) * (dy - h / 2))
          : sqrt(dx * dx + dy * dy);
      if (score < bestScore) {
        bestScore = score;
        best = p;
      }
    }
    return best;
  }

  /// The pure-Dart projection below assumes a north-up, top-down camera. With
  /// tilt (3D / navigation) or rotation it would hit the wrong places.
  bool get _upright {
    final c = mapController?.cameraPosition;
    if (c == null) return false;
    final bearing = c.bearing % 360;
    return c.tilt < 1 && (bearing < 1 || bearing > 359);
  }

  /// Tap on a grey (unselected) route line selects that route. Uses the
  /// renderer query, so it also works with tilt / rotation.
  Future<void> _pickRouteOnMap(Point<double> pt) async {
    if (isLive || routes.length < 2) return;
    try {
      final hits = await mapController!.queryRenderedFeaturesInRect(
        Rect.fromCenter(
          center: Offset(pt.x, pt.y),
          width: _routeTapSize,
          height: _routeTapSize,
        ),
        [_altLayer],
        null,
      );
      for (final h in hits) {
        final props = (h as Map)['properties'] as Map?;
        final idx = int.tryParse('${props?['idx']}');
        if (idx != null) {
          await selectRoute(idx);
          return;
        }
      }
    } catch (_) {
      /* renderer query failed: ignore the tap */
    }
  }

  /// Instant feedback: UI state, haptic, animation and the first map update all
  /// happen immediately. The "selected" look swaps in as soon as its image is
  /// ready (a normal pin stands in for a few ms if it isn't cached yet).
  Future<void> selectPlace(MlPlaceModel p) async {
    // Same pin: do nothing. (Must come before resetRoute, otherwise tapping the
    // destination pin during navigation would cancel the route.)
    if (selected.value?.id == p.id) return;

    if (isRouting) await resetRoute(next: MapMode.placeDetail);

    openPlaceDetail();

    final prev = selected.value;

    selected.value = p; // carousel highlight updates immediately
    HapticFeedback.selectionClick();

    // Make sure the place is drawn even if it isn't in the last viewport sync.
    if (!_shown.any((s) => s.id == p.id)) _shown = [..._shown, p];

    _animateScale(p.id, 0.6, 1.0, ms: 350, curve: Curves.easeOutBack); // pop in
    if (prev != null) {
      // previous marker is back on its normal image; ease it down
      _animateScale(prev.id, 1.15, 1.0, ms: 200, curve: Curves.easeOut);
    }
    _pushNow(); // previous resets + new pin pops, no waiting

    // Build only what's missing for this one place, then show the real look.
    await Future.wait([
      _ensurePhoto(p, true),
      _ensurePhoto(p, false),
      _ensureIcon(p),
    ]);
    if (selected.value?.id == p.id) _pushNow(); // skip if another tap won

    mapController?.moveCamera(.newLatLng(LatLng(p.lat, p.lng)));
  }

  Future<void> deselectPlace() async {
    if (isRouting) await resetRoute();
    final prev = selected.value;
    if (prev == null) return;
    selected.value = null;
    _animateScale(prev.id, 1.15, 1.0, ms: 200, curve: Curves.easeOut);
    _pushNow(); // normal image is already cached: instant reset, no sync
  }

  /// Zoom at which a category stops being a dot and becomes an icon pin.
  bool isLevelReached(PlaceCategory c) {
    return switch (c) {
      .mall => zoom.value >= 16,
      .eatRelax => zoom.value >= 15,
      .rental => zoom.value >= 14,
      .evStation => zoom.value >= 12,
      _ => zoom.value >= 8,
    };
  }

  void setStyle(int i) {
    _styleReady = false;
    styleIndex.value = i;
  }

  void toggleDark() {
    _styleReady = false;
    isDark.toggle();
  }

  Future<void> toggle3D() async {
    is3D.toggle();
    if (is3D.value) {
      await _add3D();
    } else {
      await _tryRemoveLayer(_bldg);
    }
    await mapController!.animateCamera(
      CameraUpdate.tiltTo(is3D.value ? 60 : 0),
    );
  }

  Future<void> _add3D() async {
    var src = style.buildingSource;

    if (src == null) return;

    try {
      await mapController!.addFillExtrusionLayer(
        src,
        _bldg,
        FillExtrusionLayerProperties(
          fillExtrusionColor: '#c4c4cc',
          fillExtrusionHeight: const ['get', 'render_height'],
          fillExtrusionBase: const ['get', 'render_min_height'],
          fillExtrusionOpacity: 0.75,
        ),
        sourceLayer: 'building',
        minzoom: 14,
        belowLayerId: _altLayer, // lowest route layer
      );
    } catch (_) {
      /* style has no building layer */
    }
  }

  Future<void> _addTraffic() async {
    await mapController!.addSource(
      _trafficSrc,
      const RasterSourceProperties(tiles: [kTrafficTileUrl], tileSize: 256),
    );
    await mapController!.addRasterLayer(
      _trafficSrc,
      _trafficLayer,
      const RasterLayerProperties(rasterOpacity: 0.85),
      belowLayerId: _altLayer, // lowest route layer
    );
  }

  Future<void> toggleTraffic() async {
    showTraffic.toggle();
    if (showTraffic.value) {
      await _addTraffic();
    } else {
      await _tryRemoveLayer(_trafficLayer);
      try {
        await mapController!.removeSource(_trafficSrc);
      } catch (_) {}
    }
  }

  Future<void> _tryRemoveLayer(String id) async {
    try {
      await mapController!.removeLayer(id);
    } catch (_) {}
  }

  // ───────────── location ─────────────
  Future<Position?> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      Get.snackbar('Location', 'Please turn on location services');
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == .denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == .denied || perm == .deniedForever) {
      Get.snackbar('Location', 'Permission denied');
      return null;
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> goToMyLocation() async {
    final p = await _currentPosition();
    if (p == null) return;
    final me = LatLng(p.latitude, p.longitude);

    // Live guidance: re-center = snap back to the navigation camera and
    // resume following the user.
    if (isLive) {
      followUser.value = true;
      await _followCamera(me);
      return;
    }

    await mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: me, zoom: 16, tilt: is3D.value ? 60 : 0),
      ),
    );
  }

  /// Kept so older callers still work.
  Future<void> previewRoute() => loadRoute();

  /// 1) Preview: fetch + draw the route for the current mode / direction and
  /// fit the camera. Safe to call repeatedly (tabs, swap, retry).
  Future<void> loadRoute() async {
    final place = selected.value;
    if (place == null) return;
    final req = ++_routeReq;

    await _posSub?.cancel();
    _posSub = null;
    _navSession++;
    _mode.value = .direction; // also leaves live mode
    await _clearNavigationMarker();
    route.value = null;
    routes.clear();
    selectedRoute.value = 0;
    routeError.value = null;
    currentStep.value = 0;
    loadingRoute.value = false;
    await _drawRoute(const []);
    await _drawAlt(const []);
    await _drawLinks(const []);

    loadingRoute.value = true;
    try {
      if (_myLatLng == null) {
        final pos = await _currentPosition();
        if (req != _routeReq) return;
        if (pos == null) {
          routeError.value = 'Location unavailable';
          return;
        }
        _myLatLng = LatLng(pos.latitude, pos.longitude);
      }
      final me = _myLatLng!;
      final all = await RoutingService.fetchAll(
        reversed.value ? place.latLng : me,
        reversed.value ? me : place.latLng,
        mode: travelMode.value,
      );
      if (req != _routeReq) return; // a newer request replaced this one
      routes.assignAll(all);
      selectedRoute.value = 0;
      route.value = all.first;
      await _showSelectedRoute();
      await mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(
          GeoUtil.bounds([for (final r in all) ...r.points]),
          left: 60,
          right: 60,
          top: 160,
          bottom: 340,
        ),
      );
    } catch (_) {
      if (req == _routeReq) routeError.value = 'No route found';
    } finally {
      if (req == _routeReq) loadingRoute.value = false;
    }
  }

  /// Draw the selected route in blue and the others in grey, plus the dotted
  /// links from the real start / end points to the road.
  Future<void> _showSelectedRoute() async {
    final i = selectedRoute.value;
    if (i < 0 || i >= routes.length) return;
    await _drawRoute(routes[i].points);
    await _drawAlt([
      for (var k = 0; k < routes.length; k++)
        if (k != i) (k, routes[k].points),
    ]);

    final dest = selected.value, me = _myLatLng;
    if (dest != null && me != null) {
      await _drawEndLinks(
        routes[i],
        reversed.value ? dest.latLng : me,
        reversed.value ? me : dest.latLng,
      );
    }
  }

  /// Route picker: tap a card to make that route the active one.
  Future<void> selectRoute(int i) async {
    if (i == selectedRoute.value || i < 0 || i >= routes.length) return;
    if (isLive) return;
    HapticFeedback.selectionClick();
    selectedRoute.value = i;
    route.value = routes[i];
    await _showSelectedRoute();
  }

  // ───────────── directions panel actions ─────────────
  bool get canCall => (selected.value?.phone ?? '').toString().isNotEmpty;

  Future<void> openDirection() async {
    if (selected.value == null) return;
    baseController.setNavBarStatus(false);
    reversed.value = false;
    _myLatLng = null; // refresh the position for this session
    changeBottomSheetMode(.direction); // markers: only the destination stays
    unawaited(_syncMarkers());
    await loadRoute();
  }

  /// X button: leave directions, keep the place selected (back to its detail).
  Future<void> closeDirection() async {
    _routeReq++;
    loadingRoute.value = false;
    await resetRoute(keepSelection: true);
    openPlaceDetail();
  }

  Future<void> setTravelMode(TravelMode m) async {
    if (travelMode.value == m && !isLive) return;
    travelMode.value = m;
    await loadRoute();
  }

  Future<void> swapEndpoints() async {
    if (isLive) return;
    reversed.toggle();
    await loadRoute();
  }

  /// "Go": live navigation in-app, or hand over to Google Maps (transit).
  Future<void> go() async {
    if (reversed.value) {
      AppToast.show('Live guidance always starts from your current location');
      return;
    }

    if (route.value == null) return;
    await startLive();
  }

  /// "Stop": back to the preview of the same route.
  Future<void> stopLive() async {
    // Stop following the user first, otherwise a late GPS fix would tilt the
    // camera back to 3D while we reset it.
    await _posSub?.cancel();
    _posSub = null;
    _navSession++;
    _mode.value = .direction;
    await _clearNavigationMarker();

    // Leave the navigation camera (zoom 17 / tilt 60 / rotated): back to a flat,
    // north-up map. Tilt stays only if the user turned the 3D toggle on.
    final cam = mapController?.cameraPosition;
    if (cam != null) {
      await mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: cam.target,
            zoom: min(cam.zoom, 15),
            tilt: is3D.value ? 60 : 0,
            bearing: 0,
          ),
        ),
      );
    }
    await loadRoute(); // redraws the route list and fits the camera
  }

  Future<void> openInGoogleMaps() async {
    final p = selected.value;
    if (p == null) return;
    final placeStr = '${p.lat},${p.lng}';
    String? meStr;
    if (reversed.value) {
      final pos = await _currentPosition();
      if (pos == null) return;
      meStr = '${pos.latitude},${pos.longitude}';
    }
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      if (reversed.value) 'origin': placeStr, // else Google uses my location
      'destination': reversed.value ? meStr! : placeStr,
      'travelmode': travelMode.value.googleMode,
    });
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar('Google Maps', 'Could not open Google Maps');
    }
  }

  Future<void> callPlace() async {
    final phone = selected.value?.phone?.toString();
    if (phone == null || phone.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  /// 2) Start live: follow user, trim passed route, reroute when off-track.
  Future<void> startLive() async {
    final r = route.value;
    if (r == null || r.points.isEmpty) return;
    final session = ++_navSession;
    await _posSub?.cancel();
    if (session != _navSession) return;
    currentStep.value = 0;
    distToNext.value = 0;
    _seg = 0;
    followUser.value = true;
    _camCmdAt = DateTime.now();
    liveRemainingM.value = r.distanceM;
    liveRemainingS.value = r.durationS;
    _bearing = r.points.length > 1
        ? (GeoUtil.bearingBetween(r.points[0], r.points[1]) + 360) % 360
        : 0.0;
    _mode.value = MapMode.live;
    await _drawAlt(const []);
    await _drawLinks(const []); // the first GPS fix redraws them if needed
    if (session != _navSession || !isLive) return;
    final initial = _myLatLng;
    if (initial != null) {
      await _updateNavigationMarker(initial);
      if (session != _navSession || !isLive) return;
      await _followCamera(initial);
    }
    if (session != _navSession || !isLive) return;
    _posSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 2,
      ),
    ).listen(_onPosition);
  }

  Future<void> _onPosition(Position p) async {
    final session = _navSession;
    final r = route.value, dest = selected.value;
    if (!isLive || r == null || dest == null || r.points.isEmpty) return;
    final here = LatLng(p.latitude, p.longitude);
    _myLatLng = here;
    _updateBearing(p);

    // Project the GPS fix onto the route, so everything we draw is ON the road.
    final snap = RouteSnap.project(here, r, from: _seg);
    if (snap == null) return;
    _seg = snap.segment;

    // Close to the road: arrow + camera sit on it. Far off: show the raw fix
    // and link it to the road with the dotted line.
    final onRoad = snap.offsetM < _snapPuckM;
    final puck = onRoad ? snap.point : here;
    await _updateNavigationMarker(puck);
    if (session != _navSession || !isLive) return;

    // ── remaining distance / time ──
    final remM = snap.metresTo(r, r.points.length - 1);
    liveRemainingM.value = remM;
    liveRemainingS.value =
        r.durationS * (remM / max(1.0, r.cum.last)).clamp(0.0, 1.0);

    // ── step tracking ──
    if (r.steps.isNotEmpty) {
      // advance once we've passed the next maneuver's point on the route
      while (currentStep.value + 1 < r.steps.length - 1 &&
          snap.segment >= r.steps[currentStep.value + 1].pointIndex) {
        currentStep.value++;
        HapticFeedback.lightImpact();
      }
      final next = r.steps[min(currentStep.value + 1, r.steps.length - 1)];
      // along-route distance: snapped point -> maneuver
      distToNext.value = snap.metresTo(r, next.pointIndex);
    }

    if (GeoUtil.dist(here, dest.latLng) < 30) {
      Get.snackbar('Navigation', 'You have arrived at ${dest.name}');
      await resetRoute();
      openExplore(); // leave the directions panel
      return;
    }

    // Off route = far from the LINE (the old check measured the distance to
    // the nearest vertex, which is large on long straight roads).
    if (snap.offsetM > 60 &&
        DateTime.now().difference(_lastReroute).inSeconds > 10) {
      _lastReroute = DateTime.now();
      try {
        final updated = await RoutingService.fetch(
          here,
          dest.latLng,
          mode: travelMode.value,
        );
        if (session != _navSession || !isLive) return;
        route.value = updated;
        currentStep.value = 0;
        _seg = 0;
        await _drawRoute(updated.points);
      } catch (_) {}
      return;
    }

    // Only the road ahead, starting ON the road (not at the raw GPS fix).
    await _drawRoute([snap.point, ...r.points.sublist(snap.nextVertex)]);
    // Dotted link only while the arrow is drawn at the raw fix.
    await _drawLinks(
      onRoad
          ? const []
          : [
              [here, snap.point],
            ],
    );
    if (session == _navSession && isLive && followUser.value) {
      await _followCamera(puck);
    }
  }

  /// 3) Reset: stop tracking, clear route, restore camera.
  /// [keepSelection] keeps the selected place (used when closing directions).
  /// [next] is the mode to fall back to (default: placeDetail when the place
  /// stays selected, otherwise explore).
  Future<void> resetRoute({bool keepSelection = false, MapMode? next}) async {
    _navSession++;
    await _posSub?.cancel();
    _posSub = null;
    await _clearNavigationMarker();
    route.value = null;
    routes.clear();
    selectedRoute.value = 0;
    currentStep.value = 0;
    await _drawRoute(const []);
    await _drawAlt(const []);
    await _drawLinks(const []);
    final cam = mapController?.cameraPosition;
    if (cam != null) {
      await mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: cam.target,
            zoom: min(cam.zoom, 15),
            tilt: is3D.value ? 60 : 0,
            bearing: 0,
          ),
        ),
      );
    }
    if (!keepSelection) selected.value = null;
    // leave routing BEFORE syncing, otherwise only the destination pin is drawn
    if (isRouting) {
      _mode.value = next ?? (keepSelection ? .placeDetail : .explore);
    }
    await _syncMarkers();
  }

  Future<void> _drawAlt(List<(int, List<LatLng>)> lines) {
    _altPts = lines;
    return _setSource(_altSrc, _altJson(lines));
  }

  Future<void> _drawRoute(List<LatLng> pts) {
    _routePts = pts;
    return _setSource(_routeSrc, _routeJson(pts));
  }

  /// Dotted links, each [gpsPoint, roadPoint] (the road end gets the white dot).
  Future<void> _drawLinks(List<List<LatLng>> links) {
    _linkPts = links;
    return _setSource(_linkSrc, _linkJson());
  }

  /// Preview: link the real start / end (your location, the place pin) to
  /// where the route actually begins / ends on the road.
  Future<void> _drawEndLinks(RouteInfo r, LatLng from, LatLng to) {
    if (r.points.isEmpty) return _drawLinks(const []);
    return _drawLinks([
      if (GeoUtil.dist(from, r.points.first) > 6) [from, r.points.first],
      if (GeoUtil.dist(to, r.points.last) > 6) [to, r.points.last],
    ]);
  }

  Map<String, dynamic> _placesJson() => {
    'type': 'FeatureCollection',
    'features': [
      for (final p in _shown)
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [p.lng, p.lat],
          },
          'properties': {
            'id': p.id,
            'color': p.category.hex,
            'imageId': _pinImage(p) ?? '', // only drawn when loaded == true
            'size': (1 / MarkerBuilder.scale) * (_scale[p.id] ?? 1.0),
            'loaded': _pinImage(p) != null,
          },
        },
    ],
  };

  Map<String, dynamic> _altJson(List<(int, List<LatLng>)> lines) => {
    'type': 'FeatureCollection',
    'features': [
      for (final (idx, pts) in lines)
        if (pts.length > 1)
          {
            'type': 'Feature',
            'properties': {'idx': idx},
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                for (final l in pts) [l.longitude, l.latitude],
              ],
            },
          },
    ],
  };

  Map<String, dynamic> _routeJson([List<LatLng> pts = const []]) => {
    'type': 'FeatureCollection',
    'features': [
      if (pts.length > 1)
        {
          'type': 'Feature',
          'properties': {},
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              for (final l in pts) [l.longitude, l.latitude],
            ],
          },
        },
    ],
  };

  Map<String, dynamic> _linkJson() => {
    'type': 'FeatureCollection',
    'features': [
      for (final l in _linkPts) ...[
        {
          'type': 'Feature',
          'properties': {},
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              for (final p in l) [p.longitude, p.latitude],
            ],
          },
        },
        {
          'type': 'Feature', // white dot on the road end
          'properties': {},
          'geometry': {
            'type': 'Point',
            'coordinates': [l.last.longitude, l.last.latitude],
          },
        },
      ],
    ],
  };

  Map<String, dynamic> _navigationJson() {
    final position = _navPosition;
    return {
      'type': 'FeatureCollection',
      'features': [
        if (isLive && position != null)
          {
            'type': 'Feature',
            'geometry': {
              'type': 'Point',
              'coordinates': [position.longitude, position.latitude],
            },
            'properties': {'bearing': _bearing},
          },
      ],
    };
  }

  void openPlaceDetail() {
    baseController.setNavBarStatus(false);
    changeBottomSheetMode(.placeDetail);
    sheetController.animateTo(
      0.5,
      duration: const Duration(milliseconds: 500),
      curve: Curves.fastOutSlowIn,
    );
  }

  void openExplore() {
    baseController.setNavBarStatus(true);
    deselectPlace();
    changeBottomSheetMode(.explore);
    sheetController.animateTo(
      0.25,
      duration: const Duration(milliseconds: 500),
      curve: Curves.fastOutSlowIn,
    );
  }

  void openSavePlace() {
    baseController.setNavBarStatus(true);
    deselectPlace();
    changeBottomSheetMode(.savePlace);
    sheetController.animateTo(
      0.75,
      duration: const Duration(milliseconds: 500),
      curve: Curves.fastOutSlowIn,
    );
  }

  void changeBottomSheetMode(MapMode mode) {
    _mode.value = mode;
  }
}
