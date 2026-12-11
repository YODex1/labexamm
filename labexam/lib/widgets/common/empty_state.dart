import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';

class EmptyStateIllustration extends StatelessWidget {
  const EmptyStateIllustration({
    super.key,
    this.size = 190,
    this.accent,
  });

  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.78,
      child: CustomPaint(
        painter: _EmptyIllustrationPainter(
          palette: context.palette,
          accent: accent ?? context.palette.primary,
        ),
      ),
    );
  }
}

class _EmptyIllustrationPainter extends CustomPainter {
  const _EmptyIllustrationPainter({required this.palette, required this.accent});

  final AppPalette palette;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint blob = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          accent.withValues(alpha: palette.isDark ? 0.22 : 0.14),
          accent.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.5),
        radius: w * 0.47,
      ));
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.45, blob);

    // Floating accent dots.
    canvas.drawCircle(
      Offset(w * 0.14, h * 0.28),
      w * 0.028,
      Paint()..color = palette.amber.withValues(alpha: 0.8),
    );
    canvas.drawCircle(
      Offset(w * 0.87, h * 0.24),
      w * 0.02,
      Paint()..color = palette.mint.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(w * 0.83, h * 0.74),
      w * 0.012,
      Paint()..color = palette.coral.withValues(alpha: 0.7),
    );

    _drawSparkle(
      canvas,
      Offset(w * 0.2, h * 0.7),
      w * 0.04,
      accent.withValues(alpha: 0.55),
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.9, h * 0.52),
      w * 0.026,
      palette.amber.withValues(alpha: 0.7),
    );

    // Task card.
    canvas.save();
    canvas.translate(w * 0.5, h * 0.53);
    canvas.rotate(-0.045);

    final double cardW = w * 0.65;
    final double cardH = h * 0.62;
    final RRect card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: cardW, height: cardH),
      Radius.circular(w * 0.055),
    );
    canvas.drawShadow(
      Path()..addRRect(card),
      Colors.black.withValues(alpha: 0.2),
      palette.isDark ? 10 : 14,
      false,
    );
    canvas.drawRRect(card, Paint()..color = palette.surface);
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.border,
    );

    // Header of the card.
    canvas.drawCircle(
      Offset(-cardW * 0.33, -cardH * 0.3),
      w * 0.038,
      Paint()..color = accent.withValues(alpha: 0.2),
    );
    canvas.drawCircle(
      Offset(-cardW * 0.33, -cardH * 0.3),
      w * 0.014,
      Paint()..color = accent,
    );
    _drawRoundedLine(
      canvas,
      Offset(-cardW * 0.2, -cardH * 0.32),
      cardW * 0.48,
      w * 0.016,
      palette.textSecondary.withValues(alpha: 0.28),
    );
    _drawRoundedLine(
      canvas,
      Offset(-cardW * 0.2, -cardH * 0.18),
      cardW * 0.32,
      w * 0.011,
      palette.textSecondary.withValues(alpha: 0.14),
    );

    // Checklist rows.
    final List<Color> rowColors = <Color>[
      palette.mint,
      palette.primary,
      palette.amber,
    ];
    for (int i = 0; i < 3; i++) {
      final double y = -cardH * 0.02 + i * cardH * 0.24;
      final double circleX = -cardW * 0.32;
      canvas.drawCircle(
        Offset(circleX, y),
        w * 0.025,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = rowColors[i].withValues(alpha: 0.55),
      );
      if (i < 2) {
        final Path check = Path()
          ..moveTo(circleX - w * 0.012, y)
          ..lineTo(circleX - w * 0.002, y + w * 0.012)
          ..lineTo(circleX + w * 0.016, y - w * 0.014);
        canvas.drawPath(
          check,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = rowColors[i],
        );
        canvas.drawCircle(
          Offset(circleX, y),
          w * 0.025,
          Paint()..color = rowColors[i].withValues(alpha: 0.18),
        );
        canvas.drawPath(
          check,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = rowColors[i],
        );
      }
      _drawRoundedLine(
        canvas,
        Offset(-cardW * 0.22, y),
        i == 1 ? cardW * 0.38 : cardW * 0.45,
        w * 0.014,
        palette.textSecondary.withValues(alpha: 0.24),
      );
      _drawRoundedLine(
        canvas,
        Offset(-cardW * 0.22, y + h * 0.047),
        i == 2 ? cardW * 0.26 : cardW * 0.32,
        w * 0.009,
        palette.textSecondary.withValues(alpha: 0.12),
      );
    }

    canvas.restore();

    // Small floating check badge.
    final Offset badgeCenter = Offset(w * 0.25, h * 0.24);
    canvas.drawCircle(
      badgeCenter,
      w * 0.055,
      Paint()..color = palette.mint,
    );
    final Path badgeCheck = Path()
      ..moveTo(badgeCenter.dx - w * 0.023, badgeCenter.dy)
      ..lineTo(badgeCenter.dx - w * 0.006, badgeCenter.dy + w * 0.017)
      ..lineTo(badgeCenter.dx + w * 0.024, badgeCenter.dy - w * 0.018);
    canvas.drawPath(
      badgeCheck,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  void _drawRoundedLine(
    Canvas canvas,
    Offset start,
    double width,
    double height,
    Color color,
  ) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(start.dx, start.dy - height / 2, width, height),
        Radius.circular(height),
      ),
      Paint()..color = color,
    );
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Color color) {
    final Path path = Path();
    for (int i = 0; i < 4; i++) {
      final double angle = i * math.pi / 2;
      final Offset outer = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      final double innerAngle = angle + math.pi / 4;
      final Offset inner = Offset(
        center.dx + math.cos(innerAngle) * radius * 0.3,
        center.dy + math.sin(innerAngle) * radius * 0.3,
      );
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _EmptyIllustrationPainter oldDelegate) {
    return oldDelegate.palette != palette || oldDelegate.accent != accent;
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.add_rounded,
    this.compact = false,
    this.accent,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final bool compact;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: (accent ?? palette.primary).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: accent ?? palette.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onAction != null)
              TextButton(
                onPressed: onAction,
                child: Text(actionLabel ?? 'Add'),
              ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: <Widget>[
          EmptyStateIllustration(accent: accent),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
              height: 1.5,
            ),
          ),
          if (onAction != null) ...<Widget>[
            const SizedBox(height: 20),
            SizedBox(
              width: 190,
              child: FilledButton.icon(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                icon: Icon(actionIcon, size: 19),
                label: Text(actionLabel ?? 'Add a task'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
