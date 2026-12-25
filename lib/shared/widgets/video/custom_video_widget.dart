import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/core/utils/enum/enum_source.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class CustomVideoWidget extends StatefulWidget {
  const CustomVideoWidget({
    super.key,
    required this.url,
    this.videoSource = .network,
    this.onCompleted,
    this.onInit,
    this.autoPlay = true,
    this.radius = 0,
    this.isVideoWithBlurBackground = false,
    this.isLooping = false,
    this.aspectRatio,
    this.onTap,
    this.enablePlayPauseDependOnVisiblilty = true,
    this.isWithHero = false,
    this.heroTag = '',
    this.isWithBoxFit = false,
    this.fit = BoxFit.cover,
    this.isMute = false,
  });

  final String url;
  final EnumSource videoSource;
  final void Function(bool isCompleted)? onCompleted;
  final void Function(CachedVideoPlayerPlus controller)? onInit;
  final bool autoPlay;
  final bool isLooping;
  final bool isVideoWithBlurBackground;
  final double radius;
  final double? aspectRatio;
  final void Function(CachedVideoPlayerPlus controller)? onTap;
  final bool enablePlayPauseDependOnVisiblilty;
  // Pair : if isWithHero = true, must provide heroTag
  final bool isWithHero;
  final String heroTag;

  // Pair
  final bool isWithBoxFit;
  final BoxFit fit;

  final bool isMute;

  @override
  State<CustomVideoWidget> createState() => _MyVideoWidgetState();
}

class _MyVideoWidgetState extends State<CustomVideoWidget> {
  late CachedVideoPlayerPlus _player;
  bool isDisposed = false;
  Timer? _debounceTimer;

  VideoPlayerController get _controller => _player.controller;

  @override
  void initState() {
    _switchSourceAndInitializeVideo();
    super.initState();
  }

  @override
  void dispose() {
    isDisposed = true;
    _player.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _switchSourceAndInitializeVideo() async {
    switch (widget.videoSource) {
      case .network:
        _player = .networkUrl(
          Uri.parse(widget.url),
          invalidateCacheIfOlderThan: removingCachedDuration,
        );
        break;
      case .file:
        _player = .file(File(widget.url));
        break;
      case .asset:
        _player = .asset(widget.url);
        break;
    }
    await _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _player.initialize().then((_) {
        if (widget.onInit != null) widget.onInit!(_player);
        if (widget.autoPlay) {
          _controller.setVolume(widget.isMute ? 0 : 1);
          _controller.play();
          _controller.setLooping(widget.isLooping);
        }
        _controller.addListener(() {
          if (widget.onCompleted != null && _controller.value.isCompleted) {
            if (_debounceTimer?.isActive ?? false) {
              _debounceTimer?.cancel();
            }
            _debounceTimer = Timer(const Duration(milliseconds: 500), () {
              widget.onCompleted!(_controller.value.isCompleted);
            });
          }
        });
        if (mounted) setState(() {});
      });
    } catch (e) {
      throw 'Error video initialization : $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isWithHero) {
      return Hero(tag: widget.heroTag, child: _videoBuilder());
    }
    return _videoBuilder();
  }

  Widget _videoBuilder() {
    if (_player.isInitialized) {
      if (widget.isVideoWithBlurBackground) {
        return Stack(
          alignment: Alignment.center,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
              child: VideoPlayer(_controller),
            ),
            SizedBox(height: double.infinity, child: _videoPlayerWidget()),
          ],
        );
      } else {
        return _videoPlayerWidget();
      }
    } else {
      return const AppLoading();
    }
  }

  Widget _videoPlayerWidget() => GestureDetector(
    onTap: () {
      if (widget.onTap != null) widget.onTap!(_player);
    },
    child: VisibilityDetector(
      key: Key(widget.url),
      onVisibilityChanged: (info) {
        if (!widget.enablePlayPauseDependOnVisiblilty) return;
        if (isDisposed) return;
        if (info.visibleFraction <= 0.5 && _controller.value.isPlaying) {
          _controller.pause();
        } else if (info.visibleFraction > 0.5 && !_controller.value.isPlaying) {
          _controller.setLooping(widget.isLooping);
          _controller.setVolume(widget.isMute ? 0 : 1);
          _controller.play();
        }
      },
      child: ClipRRect(
        borderRadius: .circular(widget.radius),
        child: widget.isWithBoxFit
            ? SizedBox.expand(
                child: FittedBox(
                  fit: widget.fit,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            : AspectRatio(
                aspectRatio:
                    widget.aspectRatio ?? _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
      ),
    ),
  );
}
