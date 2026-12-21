import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Lightweight [CustomPaint] line chart for readiness scores (0-100%).
class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({
    super.key,
    required this.scores,
    this.height = 120,
  });

  final List<int> scores;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Semantics(
        label: 'Readiness score trend from ${scores.first}% to ${scores.last}%',
        child: CustomPaint(
          painter: _TrendPainter(
            scores: scores,
            lineColor: scheme.secondary,
            fillColor: scheme.secondary.withAlpha(36),
            gridColor: scheme.outlineVariant.withAlpha(130),
            dotColor: scheme.primary,
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.scores,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.dotColor,
  });

  final List<int> scores;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.length < 2) return;

    const double padLeft = 10;
    const double padRight = 10;
    const double padTop = 14;
    const double padBottom = 18;
    final double chartW = size.width - padLeft - padRight;
    final double chartH = size.height - padTop - padBottom;

    // Horizontal reference grid lines (0%, 50%, 100%)
    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final double frac in <double>[0.0, 0.5, 1.0]) {
      final double y = padTop + chartH * (1 - frac);
      canvas.drawLine(
        Offset(padLeft, y),
        Offset(padLeft + chartW, y),
        gridPaint,
      );
    }

    final List<Offset> points = <Offset>[];
    for (int i = 0; i < scores.length; i++) {
      final double x = padLeft + chartW * (i / (scores.length - 1));
      final double clamped = scores[i].clamp(0, 100) / 100.0;
      final double y = padTop + chartH * (1 - clamped);
      points.add(Offset(x, y));
    }

    final Path linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final Path fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, padTop + chartH)
      ..lineTo(points.first.dx, padTop + chartH)
      ..close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    final Paint dotPaint = Paint()..color = dotColor;
    final Paint ringPaint = Paint()
      ..color = AppTheme.lightSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final Offset pt in points) {
      canvas.drawCircle(pt, 4.5, dotPaint);
      canvas.drawCircle(pt, 4.5, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.scores != scores || oldDelegate.lineColor != lineColor;
  }
}
