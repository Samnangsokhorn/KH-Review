import 'package:flutter/material.dart';

class BlurWrapper extends StatelessWidget {
  const BlurWrapper({
    super.key,
    required this.child,
    this.borderRadius = .zero,
    this.blur = 10,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: .blur(sigmaX: blur, sigmaY: blur),
        child: child,
      ),
    );
  }
}
