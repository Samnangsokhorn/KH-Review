import 'dart:async';
import 'dart:ui';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class VideoPickerPlayerWidget extends StatefulWidget {
  const VideoPickerPlayerWidget({
    super.key,
    required this.videoAsset,
    this.onCompleted,
    this.onInit,
    this.autoPlay = true,
    this.radius = 0,
    this.isVideoWithBlurBackground = false,
    this.isLooping = true,
    this.aspectRatio,
  });

  final AssetEntity videoAsset;
  final void Function(bool isCompleted)? onCompleted;
  final void Function(CachedVideoPlayerPlus controller)? onInit;
  final bool autoPlay;
  final bool isLooping;
  final bool isVideoWithBlurBackground;
  final double radius;
  final double? aspectRatio;

  @override
  State<VideoPickerPlayerWidget> createState() => _MyVideoWidgetState();
}

class _MyVideoWidgetState extends State<VideoPickerPlayerWidget> {
  CachedVideoPlayerPlus? _player;
  VideoPlayerController? get _controller => _player?.controller;

  bool isDisposed = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    _initializeVideo();
    super.initState();
  }

  @override
  void dispose() {
    isDisposed = true;
    _player?.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    try {
      final file = await widget.videoAsset.file;
      if (file != null) {
        _player = CachedVideoPlayerPlus.file(file)
          ..initialize().then((_) async {
            if (widget.onInit != null) widget.onInit!(_player!);
            if (widget.autoPlay) {
              if (_player != null && _controller != null) {
                _controller!.play();
                if (widget.isLooping) _controller!.setLooping(true);
              }
            }
            _controller!.addListener(() {
              if (widget.onCompleted != null &&
                  _controller!.value.isCompleted) {
                if (_debounceTimer?.isActive ?? false) {
                  _debounceTimer?.cancel();
                }
                _debounceTimer = Timer(const Duration(milliseconds: 100), () {
                  widget.onCompleted!(_controller!.value.isCompleted);
                });
              }
            });
            if (mounted) setState(() {});
          });
      }
    } catch (e) {
      throw 'Error video initialization : $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_player == null || _controller == null) return const SizedBox.shrink();
    return _player!.isInitialized
        ? widget.isVideoWithBlurBackground
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
                      child: VideoPlayer(_controller!),
                    ),
                    SizedBox(height: double.infinity, child: _myPlayerWidget()),
                  ],
                )
              : _myPlayerWidget()
        : const AppLoading();
  }

  Widget _myPlayerWidget() => VisibilityDetector(
    key: Key(widget.videoAsset.id),
    onVisibilityChanged: (info) {
      if (isDisposed) return;
      if (info.visibleFraction <= 0.5 && _controller!.value.isPlaying) {
        _controller!.pause();
      } else if (info.visibleFraction > 0.5 && !_controller!.value.isPlaying) {
        _controller!.play();
      }
    },
    child: ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: AspectRatio(
        aspectRatio: widget.aspectRatio ?? _controller!.value.aspectRatio,
        child: VideoPlayer(_controller!),
      ),
    ),
  );
}
