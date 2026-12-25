import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:travel_project/core/widgets/text/app_text.dart';
import 'package:travel_project/core/theme/app_colors.dart';

const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFF2D78), Color(0xFFF5222D)],
);

class CouponTicket extends StatelessWidget {
  const CouponTicket({
    super.key,
    this.title = '20% OFF',
    this.subtitle = r'Booking Room $50-$40',
    this.buttonText = 'Claim',
    this.onClaim,
    this.height = 55,
    this.dividerFraction = 0.65,
    this.borderWidth = 5,
  });

  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback? onClaim;
  final double height;
  final double dividerFraction;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TicketPainter(
          dividerFraction: dividerFraction,
          borderWidth: borderWidth,
        ),
        child: Padding(
          padding: .symmetric(horizontal: borderWidth + 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .start,
                  children: [
                    AppText(
                      text: title,
                      fontSize: 15,
                      fontWeight: .w600,
                      color: AppColors.black,
                      enableResponsive: false,
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      text: subtitle,
                      color: AppColors.black.withValues(alpha: 0.5),
                      enableResponsive: false,
                      fontSize: 11,
                    ),
                  ],
                ),
              ),
              const Gap(30),
              _ClaimButton(text: buttonText, onTap: onClaim),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClaimButton extends StatelessWidget {
  const _ClaimButton({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: _gradient,
          borderRadius: .circular(6),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF5222D).withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: .circular(6),
          onTap: onTap,
          child: Padding(
            padding: const .symmetric(horizontal: 10, vertical: 5),
            child: AppText(
              text: text,
              color: AppColors.white,
              fontSize: 14,
              fontWeight: .w500,
              enableResponsive: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketPainter extends CustomPainter {
  _TicketPainter({required this.dividerFraction, required this.borderWidth});

  final double dividerFraction;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final borderPaint = Paint()..shader = _gradient.createShader(rect);

    // Outer gradient shape + white inner body.
    final outer = RRect.fromRectAndRadius(rect, const .circular(10));
    final inner = outer.deflate(borderWidth);
    canvas.drawRRect(outer, borderPaint);
    canvas.drawRRect(inner, Paint()..color = Colors.white);

    // Notches at the top and bottom of the divider.
    final dx = size.width * dividerFraction;
    const notchRadius = 5.0;
    canvas.drawCircle(Offset(dx, inner.top), notchRadius, borderPaint);
    canvas.drawCircle(Offset(dx, inner.bottom), notchRadius, borderPaint);

    // Scalloped left edge.
    const scallopRadius = 3.0;
    const spacing = 10.0;
    const pad = 5.0;
    final count = ((inner.height - pad * 2) / spacing).floor() + 1;
    final startY = inner.top + (inner.height - (count - 1) * spacing) / 2;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(
        Offset(inner.left, startY + i * spacing),
        scallopRadius,
        borderPaint,
      );
    }

    final dashPaint = Paint()
      ..color = const Color(0xFFFF5A5F).withValues(alpha: 0.7)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const dash = 3.0, gap = 3.0;
    var y = inner.top + notchRadius + 2;
    final endY = inner.bottom - notchRadius - 2;
    while (y < endY) {
      canvas.drawLine(
        Offset(dx, y),
        Offset(dx, (y + dash).clamp(0, endY).toDouble()),
        dashPaint,
      );
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _TicketPainter old) =>
      old.dividerFraction != dividerFraction || old.borderWidth != borderWidth;
}
