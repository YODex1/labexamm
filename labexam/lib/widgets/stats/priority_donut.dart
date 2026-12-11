import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../models/task_priority.dart';

class PriorityDonut extends StatelessWidget {
  const PriorityDonut({
    super.key,
    required this.counts,
    this.size = 142,
  });

  final Map<TaskPriority, int> counts;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final int total = counts.values.fold<int>(0, (sum, value) => sum + value);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _DonutPainter(
              counts: counts,
              total: total,
              progress: progress,
              palette: palette,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$total',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  Text(
                    total == 1 ? 'task' : 'tasks',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.counts,
    required this.total,
    required this.progress,
    required this.palette,
  });

  final Map<TaskPriority, int> counts;
  final int total;
  final double progress;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 16;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = palette.track;
    canvas.drawCircle(center, radius, trackPaint);

    if (total == 0) return;

    const double gap = 0.055;
    double startAngle = -math.pi / 2;

    for (final TaskPriority priority in TaskPriority.values) {
      final int count = counts[priority] ?? 0;
      if (count == 0) continue;
      final double fullSweep = (count / total) * math.pi * 2;
      final double sweep = math.max(0.03, fullSweep - gap);
      final Paint segmentPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = priority.color(palette);

      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        sweep * progress,
        false,
        segmentPaint,
      );
      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.counts != counts ||
        oldDelegate.total != total ||
        oldDelegate.palette != palette;
  }
}
