import 'package:travel_project/features/app/base/base.dart';

class OutlinedText extends StatelessWidget {
  const OutlinedText(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.enableResponsive = true,
    this.style,
  });

  final String text;
  final double fontSize;
  final bool enableResponsive;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textStyle =
        style ??
        TextStyle(
          fontSize: enableResponsive ? getResponsive(fontSize) : fontSize,
          fontWeight: FontWeight.w700,
          height: 1.4,
        );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.translate(
          offset: const Offset(0, 3),
          child: Text(
            text,
            style: textStyle.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 10
                ..strokeJoin = StrokeJoin.round
                // shadow
                ..color = Theme.of(context).primaryColor.withValues(alpha: 0.18)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
            ),
          ),
        ),

        // Thick white outline
        Text(
          text,
          style: textStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..strokeJoin = StrokeJoin.round
              ..color = Colors.white,
          ),
        ),

        // Blue text
        Text(text, style: textStyle.copyWith(color: const Color(0xFF1677FF))),
      ],
    );
  }
}
