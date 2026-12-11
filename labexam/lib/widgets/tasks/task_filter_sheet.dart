import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../models/task_category.dart';
import '../../services/task_query_service.dart';
import '../common/choice_pill.dart';
import '../common/gradient_button.dart';

class TaskFilterResult {
  const TaskFilterResult({
    required this.category,
    required this.sort,
    required this.ascending,
  });

  final TaskCategory? category;
  final TaskSort sort;
  final bool ascending;
}

Future<TaskFilterResult?> showTaskFilterSheet(
  BuildContext context, {
  required TaskCategory? category,
  required TaskSort sort,
  required bool ascending,
}) {
  return showModalBottomSheet<TaskFilterResult>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _TaskFilterSheet(
      category: category,
      sort: sort,
      ascending: ascending,
    ),
  );
}

class _TaskFilterSheet extends StatefulWidget {
  const _TaskFilterSheet({
    required this.category,
    required this.sort,
    required this.ascending,
  });

  final TaskCategory? category;
  final TaskSort sort;
  final bool ascending;

  @override
  State<_TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<_TaskFilterSheet> {
  late TaskCategory? _category;
  late TaskSort _sort;
  late bool _ascending;

  @override
  void initState() {
    super.initState();
    _category = widget.category;
    _sort = widget.sort;
    _ascending = widget.ascending;
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 2, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Filter & sort',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Shape the list around your focus.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _category = null;
                      _sort = TaskSort.dueDate;
                      _ascending = true;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SheetLabel(label: 'Category'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoicePill(
                  label: 'All',
                  icon: Icons.grid_view_rounded,
                  selected: _category == null,
                  compact: true,
                  onTap: () => setState(() => _category = null),
                ),
                for (final TaskCategory category in TaskCategory.values)
                  ChoicePill(
                    label: category.label,
                    icon: category.visuals(context).icon,
                    selected: _category == category,
                    compact: true,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            _SheetLabel(label: 'Sort by'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: palette.surfaceAlt,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: TaskSort.values.map((sort) {
                  final bool selected = _sort == sort;
                  final bool isLast = sort == TaskSort.values.last;
                  return Column(
                    children: <Widget>[
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.vertical(
                            top: sort == TaskSort.values.first
                                ? const Radius.circular(20)
                                : Radius.zero,
                            bottom: isLast
                                ? const Radius.circular(20)
                                : Radius.zero,
                          ),
                          onTap: () => setState(() => _sort = sort),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  _sortIcon(sort),
                                  size: 18,
                                  color: selected
                                      ? palette.primary
                                      : palette.textSecondary,
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Text(
                                    sort.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? palette.primary
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: selected
                                          ? palette.primary
                                          : palette.textSecondary.withValues(
                                              alpha: 0.4,
                                            ),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!isLast)
                        Divider(
                          height: 1,
                          indent: 43,
                          endIndent: 14,
                          color: palette.border,
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            _SheetLabel(label: 'Order'),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: ChoicePill(
                    label: 'Ascending',
                    icon: Icons.arrow_upward_rounded,
                    selected: _ascending,
                    compact: true,
                    onTap: () => setState(() => _ascending = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoicePill(
                    label: 'Descending',
                    icon: Icons.arrow_downward_rounded,
                    selected: !_ascending,
                    compact: true,
                    onTap: () => setState(() => _ascending = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Apply filters',
              icon: Icons.tune_rounded,
              onPressed: () {
                Navigator.of(context).pop(
                  TaskFilterResult(
                    category: _category,
                    sort: _sort,
                    ascending: _ascending,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _sortIcon(TaskSort sort) {
    switch (sort) {
      case TaskSort.dueDate:
        return Icons.event_rounded;
      case TaskSort.priority:
        return Icons.flag_rounded;
      case TaskSort.created:
        return Icons.auto_awesome_rounded;
      case TaskSort.title:
        return Icons.sort_by_alpha_rounded;
    }
  }
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.palette.textSecondary,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
