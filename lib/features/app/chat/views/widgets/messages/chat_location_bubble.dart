import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatLocationBubble extends StatefulWidget {
  const ChatLocationBubble({
    super.key,
    required this.location,
    required this.borderRadius,
  });

  final ChatLocation location;
  final BorderRadius borderRadius;

  @override
  State<ChatLocationBubble> createState() => _ChatLocationBubbleState();
}

class _ChatLocationBubbleState extends State<ChatLocationBubble> {
  static const _zoom = 16.5;
  static const _maximumCachedSnapshots = 24;
  static const _androidSnapshotAttempts = 10;
  static const _androidSnapshotInterval = Duration(milliseconds: 700);
  static final Map<String, Uint8List> _snapshotCache = {};

  GoogleMapController? _mapController;
  Uint8List? _snapshot;
  int _captureGeneration = 0;
  bool _snapshotCaptureStarted = false;

  String get _snapshotKey =>
      'loaded-v2:${widget.location.latitude.toStringAsFixed(5)}:'
      '${widget.location.longitude.toStringAsFixed(5)}';

  @override
  void initState() {
    super.initState();
    _snapshot = _snapshotCache[_snapshotKey];
  }

  @override
  void didUpdateWidget(covariant ChatLocationBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location.latitude == widget.location.latitude &&
        oldWidget.location.longitude == widget.location.longitude) {
      return;
    }

    _captureGeneration++;
    _mapController = null;
    _snapshot = _snapshotCache[_snapshotKey];
    _snapshotCaptureStarted = false;
  }

  @override
  void dispose() {
    _captureGeneration++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = LatLng(widget.location.latitude, widget.location.longitude);
    final width = (MediaQuery.sizeOf(context).width * 0.78).clamp(220.0, 330.0);

    return Semantics(
      button: true,
      label: 'Open ${widget.location.title} in maps',
      excludeSemantics: true,
      onTap: _openInMaps,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: SizedBox(
          width: width,
          height: 165,
          child: Platform.isAndroid || Platform.isIOS
              ? _buildMobileMap(target)
              : _LocationFallback(
                  location: widget.location,
                  onTap: _openInMaps,
                ),
        ),
      ),
    );
  }

  Widget _buildMobileMap(LatLng target) {
    final snapshot = _snapshot;
    if (snapshot != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _openInMaps,
        child: Image.memory(
          snapshot,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openInMaps,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: IgnorePointer(
          child: GoogleMap(
            key: ValueKey('chat-location-map-$_snapshotKey'),
            style: mapStyle,
            initialCameraPosition: CameraPosition(target: target, zoom: _zoom),
            markers: {
              Marker(
                markerId: const MarkerId('chat-location'),
                position: target,
              ),
            },
            liteModeEnabled: Platform.isAndroid,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            zoomGesturesEnabled: false,
            scrollGesturesEnabled: false,
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              if (Platform.isAndroid) _captureAndroidSnapshot(controller);
            },
            onCameraIdle: Platform.isIOS ? _captureMapSnapshot : null,
          ),
        ),
      ),
    );
  }

  void _captureMapSnapshot() {
    final controller = _mapController;
    if (controller == null || _snapshotCaptureStarted) return;

    _snapshotCaptureStarted = true;
    final generation = ++_captureGeneration;
    unawaited(_takeMapSnapshot(controller, generation));
  }

  Future<void> _takeMapSnapshot(
    GoogleMapController controller,
    int generation,
  ) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || generation != _captureGeneration) return;

    try {
      final snapshot = await controller.takeSnapshot();
      if (!mounted ||
          generation != _captureGeneration ||
          snapshot == null ||
          snapshot.isEmpty) {
        return;
      }

      await _useSnapshot(snapshot, controller, generation);
    } catch (_) {
      _snapshotCaptureStarted = false;
    }
  }

  // A live map is a platform view, which is expensive to scroll on Android.
  // Lite mode reports neither camera idle nor map loaded through the plugin,
  // so accept a snapshot once two in a row match and it contains map detail.
  // Otherwise the live map stays, as before.
  void _captureAndroidSnapshot(GoogleMapController controller) {
    if (_snapshotCaptureStarted) return;

    _snapshotCaptureStarted = true;
    final generation = ++_captureGeneration;
    unawaited(_pollAndroidSnapshot(controller, generation));
  }

  Future<void> _pollAndroidSnapshot(
    GoogleMapController controller,
    int generation,
  ) async {
    Uint8List? previous;
    for (var attempt = 0; attempt < _androidSnapshotAttempts; attempt++) {
      await Future<void>.delayed(_androidSnapshotInterval);
      if (!mounted || generation != _captureGeneration) return;

      final Uint8List? snapshot;
      try {
        snapshot = await controller.takeSnapshot();
      } catch (_) {
        continue;
      }
      if (!mounted || generation != _captureGeneration) return;
      if (snapshot == null || snapshot.isEmpty) continue;

      if (previous != null &&
          listEquals(previous, snapshot) &&
          await _hasMapDetail(snapshot)) {
        if (!mounted || generation != _captureGeneration) return;
        await _useSnapshot(snapshot, controller, generation);
        return;
      }
      previous = snapshot;
    }
  }

  Future<void> _useSnapshot(
    Uint8List snapshot,
    GoogleMapController controller,
    int generation,
  ) async {
    // Decode before swapping so the map is never replaced by an empty frame.
    await precacheImage(MemoryImage(snapshot), context);
    if (!mounted || generation != _captureGeneration) return;

    if (_snapshotCache.length >= _maximumCachedSnapshots) {
      _snapshotCache.remove(_snapshotCache.keys.first);
    }
    _snapshotCache[_snapshotKey] = snapshot;
    setState(() => _snapshot = snapshot);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mapController == controller) {
        _mapController = null;
      }
    });
  }

  /// Rejects the flat placeholder shown before lite-mode tiles render.
  static Future<bool> _hasMapDetail(Uint8List bytes) async {
    const minimumColors = 8;
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 48);
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null) return false;

        final colors = <int>{};
        for (var i = 0; i + 2 < data.lengthInBytes; i += 4) {
          // Quantize so compression noise does not count as detail.
          colors.add(
            (data.getUint8(i) >> 4) << 8 |
                (data.getUint8(i + 1) >> 4) << 4 |
                data.getUint8(i + 2) >> 4,
          );
          if (colors.length >= minimumColors) return true;
        }
        return false;
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  Future<void> _openInMaps() {
    return launchUrl(
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '${widget.location.latitude},${widget.location.longitude}',
      }),
      mode: LaunchMode.externalApplication,
    );
  }
}

class _LocationFallback extends StatelessWidget {
  const _LocationFallback({required this.location, required this.onTap});

  final ChatLocation location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 46,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  location.title,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
