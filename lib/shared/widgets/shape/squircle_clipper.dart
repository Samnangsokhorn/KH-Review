import 'package:flutter/material.dart';
import 'package:travel_project/core/theme/app_colors.dart';

class AppSquircleClipper extends StatelessWidget {
  final Widget? child;
  final double cornerSmoothness;
  final Color? borderColor;
  final double? borderWidth;

  const AppSquircleClipper({
    super.key,
    this.child,
    this.cornerSmoothness = 1,
    this.borderColor = AppColors.transparent,
    this.borderWidth = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    if (borderColor == null && borderWidth == null) {
      return ClipPath(
        clipper: SquircleClipper(cornerSmoothness: cornerSmoothness),
        child: child,
      );
    }
    return CustomPaint(
      foregroundPainter: _SquircleBorderPainter(
        cornerSmoothness: cornerSmoothness,
        color: borderColor ?? AppColors.transparent,
        strokeWidth: borderWidth ?? 0.0,
      ),
      child: ClipPath(
        clipper: SquircleClipper(cornerSmoothness: cornerSmoothness),
        child: child,
      ),
    );
  }
}

Path createSquirclePath(Size size, {required double cornerSmoothness}) {
  final Path path = Path();
  final double w = size.width;
  final double h = size.height;
  final double r = w * cornerSmoothness * 0.55; // Controls curve intensity

  // Start from top-left
  path.moveTo(r, 0);

  // Top side
  path.lineTo(w - r, 0);

  // Top-right curve (cubic bezier for smoother squircle)
  path.cubicTo(w - r * 0.2, 0, w, r * 0.2, w, r);

  // Right side
  path.lineTo(w, h - r);

  // Bottom-right curve
  path.cubicTo(w, h - r * 0.2, w - r * 0.2, h, w - r, h);

  // Bottom side
  path.lineTo(r, h);

  // Bottom-left curve
  path.cubicTo(r * 0.2, h, 0, h - r * 0.2, 0, h - r);

  // Left side
  path.lineTo(0, r);

  // Top-left curve
  path.cubicTo(0, r * 0.2, r * 0.2, 0, r, 0);

  path.close();
  return path;
}

class SquircleClipper extends CustomClipper<Path> {
  final double cornerSmoothness;

  const SquircleClipper({this.cornerSmoothness = 1});

  @override
  Path getClip(Size size) {
    return createSquirclePath(size, cornerSmoothness: cornerSmoothness);
  }

  @override
  bool shouldReclip(covariant SquircleClipper oldClipper) {
    return oldClipper.cornerSmoothness != cornerSmoothness;
  }
}

class _SquircleBorderPainter extends CustomPainter {
  final double cornerSmoothness;
  final Color color;
  final double strokeWidth;

  const _SquircleBorderPainter({
    required this.cornerSmoothness,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = createSquirclePath(size, cornerSmoothness: cornerSmoothness);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SquircleBorderPainter oldDelegate) {
    return oldDelegate.cornerSmoothness != cornerSmoothness ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
