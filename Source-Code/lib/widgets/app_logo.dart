import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Catchy custom emblem for Breachly Legal Awareness.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 40,
    this.showWordmark = false,
  });

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Widget badge = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _ShieldLogoPainter(),
        child: Center(
          child: Icon(
            Icons.verified_user_rounded,
            size: size * 0.46,
            color: Colors.white,
          ),
        ),
      ),
    );

    if (!showWordmark) return badge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        badge,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Legal Awareness',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            Text(
              'by Breachly',
              style: textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShieldLogoPainter extends CustomPainter {
  const _ShieldLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path shield = Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..lineTo(w * 0.90, h * 0.18)
      ..lineTo(w * 0.90, h * 0.48)
      ..quadraticBezierTo(w * 0.88, h * 0.78, w * 0.5, h * 0.96)
      ..quadraticBezierTo(w * 0.12, h * 0.78, w * 0.10, h * 0.48)
      ..lineTo(w * 0.10, h * 0.18)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          AppTheme.primaryNavy,
          AppTheme.secondaryRoyalBlue,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final Paint borderPaint = Paint()
      ..color = Colors.white.withAlpha(70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04;

    canvas.drawPath(shield, fillPaint);
    canvas.drawPath(shield, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ShieldLogoPainter oldDelegate) => false;
}
