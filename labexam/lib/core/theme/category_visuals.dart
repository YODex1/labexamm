import 'package:flutter/material.dart';

import '../../models/task_category.dart';
import '../../models/task_priority.dart';
import 'app_palette.dart';

class CategoryVisuals {
  const CategoryVisuals({
    required this.icon,
    required this.color,
    required this.softColor,
  });

  final IconData icon;
  final Color color;
  final Color softColor;
}

extension TaskCategoryVisualsX on TaskCategory {
  CategoryVisuals visuals(BuildContext context) {
    final AppPalette palette = context.palette;
    switch (this) {
      case TaskCategory.personal:
        return CategoryVisuals(
          icon: Icons.favorite_rounded,
          color: palette.coral,
          softColor: palette.coralSoft,
        );
      case TaskCategory.work:
        return CategoryVisuals(
          icon: Icons.work_rounded,
          color: palette.sky,
          softColor: palette.skySoft,
        );
      case TaskCategory.school:
        return CategoryVisuals(
          icon: Icons.school_rounded,
          color: palette.amber,
          softColor: palette.amberSoft,
        );
      case TaskCategory.others:
        return CategoryVisuals(
          icon: Icons.auto_awesome_rounded,
          color: palette.teal,
          softColor: palette.tealSoft,
        );
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.personal:
        return Icons.favorite_rounded;
      case TaskCategory.work:
        return Icons.work_rounded;
      case TaskCategory.school:
        return Icons.school_rounded;
      case TaskCategory.others:
        return Icons.auto_awesome_rounded;
    }
  }
}

extension TaskPriorityVisualsX on TaskPriority {
  Color color(AppPalette palette) {
    switch (this) {
      case TaskPriority.low:
        return palette.mint;
      case TaskPriority.medium:
        return palette.amber;
      case TaskPriority.high:
        return palette.coral;
    }
  }

  Color softColor(AppPalette palette) {
    switch (this) {
      case TaskPriority.low:
        return palette.mintSoft;
      case TaskPriority.medium:
        return palette.amberSoft;
      case TaskPriority.high:
        return palette.coralSoft;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskPriority.low:
        return Icons.keyboard_arrow_down_rounded;
      case TaskPriority.medium:
        return Icons.remove_rounded;
      case TaskPriority.high:
        return Icons.keyboard_arrow_up_rounded;
    }
  }
}
