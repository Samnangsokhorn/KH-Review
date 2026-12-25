import '../chat.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ChatNearbyPlace {
  const ChatNearbyPlace({
    required this.name,
    required this.description,
    required this.distanceMetres,
    required this.location,
  });

  final String name;
  final String description;
  final int distanceMetres;
  final ChatLocation location;
}

class ChatMapController extends GetxController {
  static const String cameraStateTag = 'chat-map-camera-state';
  static const String selectedLocationTag = 'chat-map-selected-location';
  static const String nearbyPlacesTag = 'chat-map-nearby-places';
  static const String searchPlacesTag = 'chat-map-search-places';

  static const double _currentLocationThresholdMetres = 25;
  static const double _minimumGeocodeDistanceMetres = 15;
  static const double _minimumNearbyRefreshDistanceMetres = 50;

  final initialCameraPosition = const CameraPosition(
    target: LatLng(11.546986, 104.864079),
    zoom: 12,
  );

  GoogleMapController? _mapController;
  LatLng? _cameraTarget;
  LatLng? _lastResolvedLocation;
  LatLng? _lastNearbyLocation;
  int _selectionGeneration = 0;
  int _nearbyGeneration = 0;
  int _searchGeneration = 0;
  Timer? _searchDebounce;
  bool _hasPositionedMap = false;
  bool _isClosed = false;

  LatLng? currentLocation;
  LatLng? selectedLocation;
  bool isCameraMoving = false;
  bool isUsingCurrentLocation = false;
  bool isResolvingAddress = false;
  String? selectedAddress;
  List<ChatNearbyPlace> nearbyPlaces = const [];
  bool isLoadingNearbyPlaces = false;
  String? nearbyPlacesError;
  String searchQuery = '';
  List<ChatLocation> searchResults = const [];
  bool isSearchingPlaces = false;
  String? searchPlacesError;

  final ChatNearbyPlacesService _nearbyPlacesService =
      ChatNearbyPlacesService();

  String? get userAvatarUrl => UserService.instance.myUserModel?.profilePicture;

  String get locationTitle => isUsingCurrentLocation
      ? 'Send my current location'
      : 'Send selected location';

  String get locationSubtitle {
    if (isUsingCurrentLocation) return 'Your current location';
    if (isResolvingAddress) return 'Finding address…';
    return selectedAddress ?? 'Selected map location';
  }

  ChatLocation? get selectedChatLocation {
    final location = selectedLocation;
    if (location == null) return null;

    final address = selectedAddress;
    return ChatLocation(
      latitude: location.latitude,
      longitude: location.longitude,
      title: isUsingCurrentLocation
          ? 'Current location'
          : address?.split(',').first.trim().isNotEmpty == true
          ? address!.split(',').first.trim()
          : 'Pinned location',
      address: isUsingCurrentLocation ? 'Your current location' : address,
    );
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(_loadCurrentLocation(animateCamera: false));
  }

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    final location = selectedLocation ?? currentLocation;
    if (location != null) {
      unawaited(_animateCameraTo(location));
    }
  }

  void detachMap(GoogleMapController controller) {
    if (identical(_mapController, controller)) {
      _mapController = null;
      _hasPositionedMap = false;
    }
  }

  void onCameraMoveStarted() {
    if (isCameraMoving) return;
    isCameraMoving = true;
    update([cameraStateTag]);
  }

  void onCameraMove(CameraPosition position) {
    // Deliberately do not rebuild or fetch while the camera is moving.
    _cameraTarget = position.target;
  }

  void onCameraIdle() {
    if (isCameraMoving) {
      isCameraMoving = false;
      update([cameraStateTag]);
    }

    final target = _cameraTarget ?? selectedLocation;
    if (target != null) unawaited(_commitSelectedLocation(target));
  }

  Future<void> moveCameraToCurrentLocation() {
    return _loadCurrentLocation(animateCamera: true);
  }

  void searchPlaces(String query) {
    final trimmedQuery = query.trim();
    searchQuery = trimmedQuery;
    _searchDebounce?.cancel();
    final generation = ++_searchGeneration;

    if (trimmedQuery.isEmpty) {
      searchResults = const [];
      isSearchingPlaces = false;
      searchPlacesError = null;
      update([searchPlacesTag]);
      return;
    }

    isSearchingPlaces = true;
    searchPlacesError = null;
    update([searchPlacesTag]);
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(_runPlaceSearch(trimmedQuery, generation)),
    );
  }

  Future<void> _runPlaceSearch(String query, int generation) async {
    final bias = selectedLocation ?? currentLocation;

    try {
      final results = await _nearbyPlacesService.search(
        query: query,
        latitude: bias?.latitude,
        longitude: bias?.longitude,
      );
      if (_isClosed || generation != _searchGeneration) return;
      searchResults = results;
    } catch (error) {
      if (_isClosed || generation != _searchGeneration) return;
      searchResults = const [];
      searchPlacesError = 'Could not search places';
      if (kDebugMode) debugPrint('Chat place-search error: $error');
    } finally {
      if (!_isClosed && generation == _searchGeneration) {
        isSearchingPlaces = false;
        update([searchPlacesTag]);
      }
    }
  }

  Future<void> selectSearchResult(ChatLocation result) async {
    final location = LatLng(result.latitude, result.longitude);
    _searchDebounce?.cancel();
    _searchGeneration++;
    searchQuery = '';
    searchResults = const [];
    isSearchingPlaces = false;
    searchPlacesError = null;
    selectedAddress = result.address ?? result.title;
    update([searchPlacesTag]);

    _cameraTarget = location;
    await _commitSelectedLocation(location, forceDetailsRefresh: true);
    await _animateCameraTo(location);
  }

  Future<void> _loadCurrentLocation({required bool animateCamera}) async {
    try {
      final locationService = LocationService.instance;
      await locationService.refresh();

      final position = locationService.position;
      if (position == null || _isClosed) return;

      final location = LatLng(position.latitude, position.longitude);
      currentLocation = location;

      if (selectedLocation == null || animateCamera) {
        _cameraTarget = location;
        await _commitSelectedLocation(location, forceDetailsRefresh: true);
      } else {
        final wasUsingCurrentLocation = isUsingCurrentLocation;
        isUsingCurrentLocation = _isNearCurrentLocation(selectedLocation!);
        if (wasUsingCurrentLocation != isUsingCurrentLocation) {
          update([selectedLocationTag]);
        }
      }

      if (animateCamera || !_hasPositionedMap) {
        await _animateCameraTo(location);
      }
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Chat current-location error: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  Future<void> _animateCameraTo(LatLng location) async {
    final controller = _mapController;
    if (controller == null) return;

    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: location, zoom: 16),
        ),
      );

      if (identical(controller, _mapController)) {
        _hasPositionedMap = true;
      }
    } catch (error) {
      // The platform map can detach while the sheet is closing.
      if (kDebugMode && identical(controller, _mapController)) {
        debugPrint('Chat map camera error: $error');
      }
    }
  }

  Future<void> _commitSelectedLocation(
    LatLng location, {
    bool forceDetailsRefresh = false,
  }) async {
    if (_isClosed) return;

    final generation = ++_selectionGeneration;
    final previousLocation = selectedLocation;
    final movedDistance = previousLocation == null
        ? double.infinity
        : _distanceBetween(previousLocation, location);

    selectedLocation = location;
    isUsingCurrentLocation = _isNearCurrentLocation(location);

    final shouldResolveAddress =
        !isUsingCurrentLocation &&
        (forceDetailsRefresh ||
            _lastResolvedLocation == null ||
            _distanceBetween(_lastResolvedLocation!, location) >=
                _minimumGeocodeDistanceMetres);

    if (isUsingCurrentLocation) {
      selectedAddress = null;
      isResolvingAddress = false;
    } else if (shouldResolveAddress) {
      isResolvingAddress = true;
    }

    if (movedDistance > 0.5 || forceDetailsRefresh) {
      update([selectedLocationTag]);
    }

    unawaited(_refreshNearbyPlaces(location, force: forceDetailsRefresh));

    if (!shouldResolveAddress) return;

    try {
      final placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (_isClosed || generation != _selectionGeneration) return;

      selectedAddress = placemarks.isEmpty
          ? 'Selected map location'
          : _formatPlacemark(placemarks.first);
      _lastResolvedLocation = location;
    } catch (error) {
      if (_isClosed || generation != _selectionGeneration) return;
      selectedAddress = 'Selected map location';
      if (kDebugMode) debugPrint('Chat reverse-geocoding error: $error');
    } finally {
      if (!_isClosed && generation == _selectionGeneration) {
        isResolvingAddress = false;
        update([selectedLocationTag]);
      }
    }
  }

  Future<void> _refreshNearbyPlaces(
    LatLng location, {
    bool force = false,
  }) async {
    final lastLocation = _lastNearbyLocation;
    if (!force &&
        lastLocation != null &&
        _distanceBetween(lastLocation, location) <
            _minimumNearbyRefreshDistanceMetres) {
      return;
    }

    _lastNearbyLocation = location;
    final generation = ++_nearbyGeneration;
    isLoadingNearbyPlaces = true;
    nearbyPlacesError = null;
    update([nearbyPlacesTag]);

    try {
      final locations = await _nearbyPlacesService.fetch(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      if (_isClosed || generation != _nearbyGeneration) return;

      nearbyPlaces = locations
          .map((nearbyLocation) {
            final distance = _distanceBetween(
              location,
              LatLng(nearbyLocation.latitude, nearbyLocation.longitude),
            ).round();
            return ChatNearbyPlace(
              name: nearbyLocation.title,
              description: nearbyLocation.address == null
                  ? _formatDistance(distance)
                  : '${_formatDistance(distance)} • ${nearbyLocation.address}',
              distanceMetres: distance,
              location: nearbyLocation,
            );
          })
          .toList(growable: false);
    } catch (error) {
      if (_isClosed || generation != _nearbyGeneration) return;
      nearbyPlaces = const [];
      nearbyPlacesError = 'Could not load nearby places';
      if (kDebugMode) debugPrint('Chat nearby-places error: $error');
    } finally {
      if (!_isClosed && generation == _nearbyGeneration) {
        isLoadingNearbyPlaces = false;
        update([nearbyPlacesTag]);
      }
    }
  }

  String _formatDistance(int metres) => metres < 1000
      ? '$metres m away'
      : '${(metres / 1000).toStringAsFixed(1)} km away';

  bool _isNearCurrentLocation(LatLng location) {
    final current = currentLocation;
    return current != null &&
        _distanceBetween(current, location) <= _currentLocationThresholdMetres;
  }

  double _distanceBetween(LatLng first, LatLng second) {
    return Geolocator.distanceBetween(
      first.latitude,
      first.longitude,
      second.latitude,
      second.longitude,
    );
  }

  String _formatPlacemark(Placemark placemark) {
    final values = <String?>[
      placemark.name,
      placemark.street,
      placemark.subLocality,
      placemark.locality,
      placemark.administrativeArea,
      placemark.country,
    ];
    final parts = <String>[];
    final normalized = <String>{};

    for (final value in values) {
      final part = value?.trim();
      if (part == null || part.isEmpty) continue;
      if (normalized.add(part.toLowerCase())) parts.add(part);
    }

    return parts.isEmpty ? 'Selected map location' : parts.join(', ');
  }

  @override
  void onClose() {
    _isClosed = true;
    _searchDebounce?.cancel();
    _selectionGeneration++;
    _nearbyGeneration++;
    _searchGeneration++;
    _mapController = null;
    super.onClose();
  }
}
