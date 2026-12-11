import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 44, this.withShadow = true});

  final double size;
  final bool withShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.violetGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: withShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.28),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Center(
            child: Icon(
              Icons.check_rounded,
              size: size * 0.58,
              color: Colors.white,
            ),
          ),
          Positioned(
            top: size * 0.11,
            right: size * 0.1,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: size * 0.2,
              color: AppColors.mint,
            ),
          ),
        ],
      ),
    );
  }
}

class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, this.logoSize = 40, this.showTagline = false});

  final double logoSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppLogo(size: logoSize),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'TaskMate',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                letterSpacing: -0.7,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (showTagline)
              Text(
                'Focus on what matters',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
