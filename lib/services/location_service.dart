import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  idle,
  loading,
  ready,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

class LocationService extends ChangeNotifier {
  LocationService._();

  static final LocationService instance = LocationService._();

  StreamSubscription<Position>? _positionSubscription;
  Future<void>? _activeRequest;
  bool _isDisposed = false;

  LocationStatus _status = .idle;
  Position? _position;
  Object? _error;

  LocationStatus get status => _status;
  Position? get position => _position;
  Object? get error => _error;
  bool get isTracking => _positionSubscription != null;
  bool get isReady => _status == .ready;

  bool _isLoadedLocationInfo = false;
  Placemark? locationInfo;

  Future<void> refresh() {
    if (_isDisposed) return Future.value();

    return _activeRequest ??= _refresh().whenComplete(() {
      _activeRequest = null;
    });
  }

  Future<void> _refresh() async {
    _setState(status: .loading, clearError: true);

    try {
      final accessStatus = await _requestAccess();
      if (_isDisposed) return;

      if (accessStatus != null) {
        _setState(status: accessStatus);
        return;
      }

      final currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(timeLimit: Duration(seconds: 10)),
      );
      if (_isDisposed) return;

      _setState(status: .ready, position: currentPosition);
    } catch (exception) {
      if (!_isDisposed) {
        _setState(status: .error, error: exception);
      }
    }
  }

  Future<void> startTracking() async {
    if (_isDisposed) return;

    await refresh();

    if (_isDisposed || !isReady || isTracking) return;

    try {
      _positionSubscription = Geolocator.getPositionStream().listen(
        (newPosition) {
          _setState(status: .ready, position: newPosition);
        },
        onError: (Object exception) {
          _positionSubscription = null;
          _setState(status: .error, error: exception);
        },
        onDone: () {
          _positionSubscription = null;
          if (!_isDisposed) notifyListeners();
        },
      );

      if (!_isDisposed) notifyListeners();
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> stopTracking() async {
    final subscription = _positionSubscription;
    _positionSubscription = null;

    await subscription?.cancel();

    if (!_isDisposed) notifyListeners();
  }

  Future<bool> openRelevantSettings() {
    if (_status == .serviceDisabled) {
      return Geolocator.openLocationSettings();
    }

    return Geolocator.openAppSettings();
  }

  Future<LocationStatus?> _requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return .serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == .denied) {
      permission = await Geolocator.requestPermission();
    }

    return switch (permission) {
      .denied => .permissionDenied,
      .deniedForever => .permissionDeniedForever,
      .whileInUse || .always => null,
      .unableToDetermine => .permissionDenied,
    };
  }

  void _setState({
    required LocationStatus status,
    Position? position,
    Object? error,
    bool clearError = false,
  }) {
    if (_isDisposed) return;

    _status = status;

    if (position != null) _position = position;
    if (clearError) _error = null;
    if (error != null) _error = error;

    notifyListeners();
  }

  @override
  void dispose() {
    if (_isDisposed) return;

    _isDisposed = true;
    final subscription = _positionSubscription;
    _positionSubscription = null;
    subscription?.cancel();
    super.dispose();
  }

  Future<void> getLocationInformation() async {
    if (_isLoadedLocationInfo || position == null) return;

    try {
      final placemarks = await placemarkFromCoordinates(
        position!.latitude,
        position!.longitude,
      );

      if (placemarks.isEmpty) {
        return;
      }
      locationInfo = placemarks.first;
    } catch (_) {
    } finally {
      _isLoadedLocationInfo = true;
    }
  }
}
