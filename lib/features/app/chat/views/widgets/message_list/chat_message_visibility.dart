import 'package:flutter/widgets.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Keeps cached message rows mounted, but mutes their animations off screen.
class ChatMessageVisibility extends StatefulWidget {
  const ChatMessageVisibility({
    super.key,
    required this.visibilityKey,
    required this.onVisibilityChanged,
    required this.child,
  });

  final Key visibilityKey;
  final ValueChanged<VisibilityInfo> onVisibilityChanged;
  final Widget child;

  @override
  State<ChatMessageVisibility> createState() => _ChatMessageVisibilityState();
}

class _ChatMessageVisibilityState extends State<ChatMessageVisibility> {
  // Allow the first frame immediately, before the first visibility report.
  bool _visible = true;

  void _handleVisibility(VisibilityInfo info) {
    if (!mounted) return;
    final visible = info.visibleFraction > 0;
    if (_visible != visible) setState(() => _visible = visible);
    widget.onVisibilityChanged(info);
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: widget.visibilityKey,
      onVisibilityChanged: _handleVisibility,
      child: TickerMode(enabled: _visible, child: widget.child),
    );
  }
}
