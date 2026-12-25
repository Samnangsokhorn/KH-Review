import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class VideoPlayerWithoutInit extends StatelessWidget {
  const VideoPlayerWithoutInit({
    super.key,
    required this.videoPlayer,
    this.radius = 15,
    this.aspectRatio,
    this.useAspectRatio = false,
    required this.isDisposed,
  });
  final CachedVideoPlayerPlus videoPlayer;
  final double radius;
  final double? aspectRatio;
  final bool useAspectRatio;
  final bool Function() isDisposed;

  VideoPlayerController get _controller => videoPlayer.controller;

  @override
  Widget build(BuildContext context) {
    if (!videoPlayer.isInitialized) return SizedBox();
    return VisibilityDetector(
      key: UniqueKey(),
      onVisibilityChanged: (info) {
        if (isDisposed()) return;
        if (info.visibleFraction <= 0.2 && _controller.value.isPlaying) {
          _controller.pause();
        } else if (info.visibleFraction > 0.2 && !_controller.value.isPlaying) {
          _controller.play();
        }
      },
      child: ClipRRect(
        borderRadius: .circular(radius),
        child: useAspectRatio
            ? AspectRatio(
                aspectRatio: aspectRatio ?? _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : SizedBox.expand(
                child: FittedBox(
                  fit: .cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                ),
              ),
      ),
    );
  }
}
