import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_palette.dart';

class AnimatedCheckbox extends StatelessWidget {
  const AnimatedCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 28,
    this.accentColor,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color? accentColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color accent = accentColor ?? palette.mint;

    return Semantics(
      checked: value,
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onChanged?.call(!value);
              },
        child: SizedBox(
          width: size + 10,
          height: size + 10,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value ? 1 : 0),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (context, progress, _) {
                return Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(
                      palette.surfaceAlt,
                      accent,
                      progress,
                    ),
                    border: Border.all(
                      color: Color.lerp(
                        palette.textSecondary.withValues(alpha: 0.4),
                        accent,
                        progress,
                      )!,
                      width: 2,
                    ),
                    boxShadow: progress > 0.5
                        ? <BoxShadow>[
                            BoxShadow(
                              color: accent.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Transform.scale(
                    scale: progress.clamp(0.0, 1.0),
                    child: Icon(
                      Icons.check_rounded,
                      size: size * 0.66,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
