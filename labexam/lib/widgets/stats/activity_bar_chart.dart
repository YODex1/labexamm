import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../models/productivity_stats.dart';

class ActivityBarChart extends StatelessWidget {
  const ActivityBarChart({super.key, required this.points});

  final List<ChartPoint> points;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return SizedBox(
      height: 188,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        key: ValueKey<String>(
          'chart-${points.map((p) => p.value).join('-')}-${points.length}',
        ),
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _BarChartPainter(
              points: points,
              progress: progress,
              palette: palette,
            ),
          );
        },
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.points,
    required this.progress,
    required this.palette,
  });

  final List<ChartPoint> points;
  final double progress;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPadding = 26;
    const double bottomPadding = 30;
    final double usableHeight = size.height - topPadding - bottomPadding;
    final int maxValue = points.fold<int>(0, (max, p) => p.value > max ? p.value : max);
    final int scaleMax = math.max(1, maxValue);

    final Paint gridPaint = Paint()
      ..color = palette.border.withValues(alpha: 0.65)
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final double y = topPadding + usableHeight * (i / 3);
      canvas.drawLine(
        Offset(2, y),
        Offset(size.width - 2, y),
        gridPaint,
      );
    }

    final double slotWidth = size.width / points.length;
    final double barWidth = math.min(
      30,
      math.max(12, slotWidth * 0.44),
    );

    for (int index = 0; index < points.length; index++) {
      final ChartPoint point = points[index];
      final bool isLatest = index == points.length - 1;
      final double centerX = slotWidth * index + slotWidth / 2;
      final double ratio = point.value / scaleMax;
      final double animatedRatio = ratio * progress;
      final double barHeight = usableHeight * animatedRatio;
      final double barTop = topPadding + usableHeight - barHeight;
      final Rect barRect = Rect.fromLTWH(
        centerX - barWidth / 2,
        barTop,
        barWidth,
        barHeight,
      );

      if (barHeight > 0.5) {
        final Paint barPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isLatest
                ? <Color>[palette.primary, palette.primary.withValues(alpha: 0.55)]
                : <Color>[
                    palette.primary.withValues(alpha: 0.32),
                    palette.primary.withValues(alpha: 0.13),
                  ],
          ).createShader(barRect);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            barRect,
            topLeft: Radius.circular(barWidth / 2),
            topRight: Radius.circular(barWidth / 2),
            bottomLeft: const Radius.circular(5),
            bottomRight: const Radius.circular(5),
          ),
          barPaint,
        );

        if (isLatest) {
          canvas.drawCircle(
            Offset(centerX, barTop - 7),
            2.6,
            Paint()..color = palette.mint,
          );
        }
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              centerX - barWidth / 2,
              topPadding + usableHeight - 2,
              barWidth,
              2,
            ),
            const Radius.circular(1),
          ),
          Paint()..color = palette.border,
        );
      }

      if (progress > 0.7 && point.value > 0) {
        _drawText(
          canvas,
          '${point.value}',
          Offset(centerX, barTop - 16),
          color: isLatest ? palette.primary : palette.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          align: TextAlign.center,
          maxWidth: slotWidth,
        );
      }

      _drawText(
        canvas,
        point.label,
        Offset(centerX, size.height - bottomPadding + 10),
        color: isLatest ? palette.primary : palette.textSecondary,
        fontSize: 9.5,
        fontWeight: isLatest ? FontWeight.w700 : FontWeight.w500,
        align: TextAlign.center,
        maxWidth: slotWidth,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    required double fontSize,
    required FontWeight fontWeight,
    TextAlign align = TextAlign.center,
    double? maxWidth,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 1,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.points != points ||
        oldDelegate.palette != palette;
  }
}
