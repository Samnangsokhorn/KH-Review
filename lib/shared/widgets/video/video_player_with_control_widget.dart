import 'dart:io';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:travel_project/core/asset/asset_images.dart';
import 'package:travel_project/core/constant/constants.dart';
import 'package:travel_project/core/utils/enum/enum_source.dart';
import 'package:travel_project/core/utils/extension/duration_extension.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class VideoPlayerWithControlWidget extends StatefulWidget {
  const VideoPlayerWithControlWidget({
    super.key,
    required this.url,
    this.onInit,
    this.radius = 0,
    this.isMute = false,
    this.videoSource = .network,
  });

  final String url;
  final void Function(CachedVideoPlayerPlus)? onInit;
  final double radius;
  final bool isMute;
  final EnumSource videoSource;

  @override
  State<VideoPlayerWithControlWidget> createState() => _MyVideoWidgetState();
}

class _MyVideoWidgetState extends State<VideoPlayerWithControlWidget>
    with SingleTickerProviderStateMixin {
  late CachedVideoPlayerPlus _player;

  bool isShowControl = true;
  bool isMute = true;

  bool isDisposed = false;
  late AnimationController _animationController;

  VideoPlayerController get _controller => _player.controller;

  Duration get position => _player.controller.value.position;

  Duration get duration => _player.controller.value.duration;

  bool get isPlaying =>
      _controller.value.isPlaying && !_controller.value.isCompleted;

  @override
  void initState() {
    isMute = widget.isMute;
    _animationController = AnimationController(vsync: this);
    _switchSourceAndInitializeVideo();
    super.initState();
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
      _player.initialize().then((_) async {
        if (widget.onInit != null) widget.onInit!(_player);
        setState(() {
          _animationController.duration = duration;
          _animationController.value =
              position.inMilliseconds / duration.inMilliseconds;
          _controller.setVolume(isMute ? 0 : 1);
          _controller.setLooping(true);
          _controller.play();
        });

        _controller.addListener(() {
          if (isDisposed) return;
          setState(() {
            _animationController.value =
                position.inMilliseconds / duration.inMilliseconds;
          });
          if (_animationController.value == 0.0) return;
          if (isPlaying) {
            _animationController.forward();
          } else {
            _animationController.stop();
          }
        });
      });
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  void dispose() {
    isDisposed = true;
    _player.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_player.isInitialized) {
      return const AppLoading();
    }
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          color: AppColors.black,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              GestureDetector(onTap: _toggleControl),
              AnimatedPositioned(
                right: 8,
                top: isShowControl ? 10 : -100,
                duration: const Duration(milliseconds: 300),
                child: SafeArea(
                  child: GestureDetector(
                    onTap: _toggleMute,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.white.withValues(alpha: 0.3),
                      child: Image.asset(
                        isMute ? AssetImages.unmute : AssetImages.mute,
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                bottom: isShowControl ? 30 : -150,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: SizedBox(
                    height: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.black.withValues(
                                alpha: 0.53,
                              ),
                              child: Icon(
                                !_controller.value.isPlaying
                                    ? CupertinoIcons.play_arrow_solid
                                    : CupertinoIcons.pause,
                                color: AppColors.white,
                                size: 15,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Card(
                              shadowColor: AppColors.transparent,
                              color: AppColors.transparent,
                              child: AnimatedBuilder(
                                animation: _animationController,
                                builder: (context, child) {
                                  return Slider(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    thumbColor: AppColors.white,
                                    activeColor: AppColors.white,
                                    inactiveColor: AppColors.white.withValues(
                                      alpha: 0.2,
                                    ),
                                    value: _animationController.value,
                                    onChangeStart: (value) =>
                                        _controller.pause(),
                                    onChanged: (value) {
                                      _controller.seekTo(
                                        Duration(
                                          milliseconds:
                                              (value * duration.inMilliseconds)
                                                  .floor(),
                                        ),
                                      );
                                    },
                                    onChangeEnd: (value) => _controller.play(),
                                  );
                                },
                              ),
                            ),
                          ),
                          AppText(
                            text:
                                '${_controller.value.position.formattedTime}/${_controller.value.duration.formattedTime}',
                            color: AppColors.white,
                            fontSize: 12,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleControl() {
    setState(() {
      isShowControl = !isShowControl;
    });
  }

  void _toggleMute() {
    _controller.setVolume(isMute ? 0 : 1);
    setState(() {
      isMute = !isMute;
    });
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else if (!_controller.value.isPlaying) {
        _controller.play();
      }
    });
  }
}
