import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:travel_project/features/media_viewer/media_preview_model.dart';
import 'package:travel_project/services/video_service.dart';
import 'package:travel_project/core/utils/helper.dart';
import 'package:travel_project/core/theme/app_colors.dart';
import 'package:travel_project/shared/widgets/image/custom_cached_image.dart';
import 'package:travel_project/core/widgets/loader/app_loading.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MomentVideoWidget extends StatefulWidget {
  final MediaPreviewModel mediaPreviewModel;
  final bool play;
  final double radius;
  final Function(CachedVideoPlayerPlus? player)? onTap;

  final bool isWithHero;
  final String? heroTag;
  final bool isForeverMute;

  const MomentVideoWidget({
    super.key,
    required this.mediaPreviewModel,
    required this.play,
    this.radius = 6,
    this.onTap,
    this.isWithHero = false,
    this.heroTag,
    this.isForeverMute = true,
  });
  @override
  State<MomentVideoWidget> createState() => _MomentVideoWidgetState();
}

class _MomentVideoWidgetState extends State<MomentVideoWidget> {
  CachedVideoPlayerPlus? _player;
  VideoPlayerController? get _controller => _player?.controller;
  bool isDisposed = false;

  bool get isPlayerNull => _player == null;

  bool get isCtlNull => _controller == null;

  MediaPreviewModel get media => widget.mediaPreviewModel;

  bool isMute = true;

  bool _isVisible = true;

  bool _isInitializing = false;

  bool play = false;

  @override
  void didUpdateWidget(covariant MomentVideoWidget oldWidget) {
    if (oldWidget.play != widget.play) {
      play = widget.play;
      if (play) {
        _play();
      } else {
        _controller?.pause();
      }
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void initState() {
    super.initState();
    loadVideo();
    isMute = media.isMute;
    play = widget.play;
  }

  void _play() {
    if (!isPlayerNull && !isCtlNull) {
      if (widget.isForeverMute) {
        _controller?.setVolume(0);
      } else {
        _controller!.setVolume(isMute ? 0 : 1);
      }
      if (_isVisible) _controller?.play();
    }
  }

  Future<void> loadVideo() async {
    if (_isInitializing) return;
    _isInitializing = true;
    _player = await VideoService.instance.loadPlayer(media.url);
    if (_isVisible && play) _play();
    if (mounted) setState(() {});
    _isInitializing = false;
  }

  @override
  Widget build(BuildContext context) {
    return widget.isWithHero
        ? Hero(tag: checkNull(widget.heroTag), child: _videoBuilder())
        : _videoBuilder();
  }

  Widget _videoBuilder() => IgnorePointer(
    ignoring: widget.onTap == null,
    child: GestureDetector(
      onTap: () {
        if (widget.onTap != null) {
          widget.onTap!(_player);
        }
      },
      child: VisibilityDetector(
        key: Key('list-moment-video-key-${widget.mediaPreviewModel.url}'),
        onVisibilityChanged: (info) {
          if (isPlayerNull || isCtlNull) return;
          _isVisible = info.visibleFraction >= 0.1;
          if (!isDisposed && _player!.isInitialized) {
            if (info.visibleFraction < 0.5 && _controller!.value.isPlaying) {
              _controller!.pause();
            } else if (info.visibleFraction >= 0.5 &&
                !_controller!.value.isPlaying &&
                play) {
              _play();
            }
          }
        },
        child: SizedBox.expand(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: Container(
              color: AppColors.black,
              child: !isPlayerNull && !isCtlNull && _player!.isInitialized
                  ? SizedBox.expand(
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _controller!.value.size.width,
                          height: _controller!.value.size.height,
                          child: VideoPlayer(_controller!),
                        ),
                      ),
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomCachedImage(
                          image: checkNull(media.thumbnailUrl),
                          radius: widget.radius,
                        ),
                        AppLoading(),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
