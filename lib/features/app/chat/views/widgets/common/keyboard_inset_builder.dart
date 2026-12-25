import 'package:flutter/widgets.dart';

typedef KeyboardInsetWidgetBuilder =
    Widget Function(BuildContext context, double bottomInset, Widget? child);

/// Rebuilds only the lightweight layout around [child] as the IME animates.
///
/// Keeping an expensive child outside [builder] prevents keyboard inset changes
/// from rebuilding that child's widget tree on every animation frame.
class KeyboardInsetBuilder extends StatelessWidget {
  const KeyboardInsetBuilder({super.key, required this.builder, this.child});

  final KeyboardInsetWidgetBuilder builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return builder(context, MediaQuery.viewInsetsOf(context).bottom, child);
  }
}
