import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../models/task_category.dart';
import '../../models/task_priority.dart';

class CategoryPill extends StatelessWidget {
  const CategoryPill({super.key, required this.category, this.compact = false});

  final TaskCategory category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final CategoryVisuals visuals = category.visuals(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: visuals.softColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            visuals.icon,
            size: compact ? 10 : 12,
            color: visuals.color,
          ),
          SizedBox(width: compact ? 3 : 4),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: visuals.color,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 9.5 : 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority, this.compact = false});

  final TaskPriority priority;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color color = priority.color(palette);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: priority.softColor(palette),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: compact ? 5 : 6,
            height: compact ? 5 : 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: compact ? 3 : 4),
          Text(
            priority.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 9.5 : 10.5,
            ),
          ),
        ],
      ),
    );
  }
}

class DuePill extends StatelessWidget {
  const DuePill({
    super.key,
    required this.label,
    this.isOverdue = false,
    this.isCompleted = false,
    this.icon = Icons.schedule_rounded,
    this.compact = false,
  });

  final String label;
  final bool isOverdue;
  final bool isCompleted;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color color = isCompleted
        ? palette.textSecondary
        : isOverdue
        ? palette.coral
        : palette.textSecondary;
    final Color background = isOverdue && !isCompleted
        ? palette.coralSoft
        : palette.surfaceAlt;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: compact ? 10 : 12, color: color),
          SizedBox(width: compact ? 3 : 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 9.5 : 10.5,
            ),
          ),
        ],
      ),
    );
  }
}
