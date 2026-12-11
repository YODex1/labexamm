import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart';
import '../../models/task.dart';
import '../../state/task_provider.dart';
import '../common/animated_checkbox.dart';
import '../common/confirm_dialog.dart';
import '../common/meta_pills.dart';

enum _TaskAction { edit, toggle, delete }

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.showDate = true,
    this.compact = false,
  });

  final Task task;
  final bool showDate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool completed = task.isCompleted;
    final bool overdue = task.isOverdue;

    return Dismissible(
      key: ValueKey<String>('task-${task.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => showConfirmDialog(
        context,
        title: 'Delete this task?',
        message:
            '"${task.title}" will be removed permanently. This cannot be undone.',
        confirmLabel: 'Delete',
      ),
      onDismissed: (_) => _deleteTask(context),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[Color(0xFFFF8FA3), Color(0xFFFF4F6E)],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => AppRouter.openTaskForm(context, task: task),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            padding: EdgeInsets.all(compact ? 13 : 15),
            decoration: BoxDecoration(
              color: completed
                  ? Color.alphaBlend(
                      palette.mint.withValues(alpha: 0.045),
                      palette.surface,
                    )
                  : palette.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: completed
                    ? palette.mint.withValues(alpha: 0.24)
                    : palette.border,
              ),
              boxShadow: completed
                  ? null
                  : <BoxShadow>[
                      BoxShadow(
                        color: palette.shadow,
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: AnimatedCheckbox(
                    value: completed,
                    semanticLabel: task.title,
                    onChanged: (_) => _toggleTask(context),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 220),
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                          fontSize: compact ? 14.5 : 15.5,
                          height: 1.3,
                          color: completed
                              ? palette.textSecondary
                              : palette.textPrimary,
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: palette.textSecondary,
                          decorationThickness: 1.6,
                        ),
                        child: Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (task.description.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          task.description.trim(),
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: palette.textSecondary,
                                height: 1.35,
                                fontSize: 11.5,
                                decoration: completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                      ],
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          CategoryPill(
                            category: task.category,
                            compact: compact,
                          ),
                          if (task.dueDate != null)
                            DuePill(
                              label: showDate
                                  ? AppDateUtils.dueWithTimeCompact(
                                      task.dueDate!,
                                    )
                                  : AppDateUtils.clock(task.dueDate!),
                              isOverdue: overdue,
                              isCompleted: completed,
                              compact: compact,
                            ),
                          if (!compact)
                            PriorityPill(
                              priority: task.priority,
                              compact: true,
                            ),
                          if (!compact &&
                              task.reminderAt != null &&
                              !completed)
                            DuePill(
                              label: 'Reminder',
                              icon: Icons.notifications_none_rounded,
                              isCompleted: completed,
                              compact: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_TaskAction>(
                  tooltip: 'Task actions',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  position: PopupMenuPosition.under,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: palette.textSecondary,
                    size: 21,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  onSelected: (action) => _handleAction(context, action),
                  itemBuilder: (context) => <PopupMenuEntry<_TaskAction>>[
                    PopupMenuItem<_TaskAction>(
                      value: _TaskAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit task',
                      ),
                    ),
                    PopupMenuItem<_TaskAction>(
                      value: _TaskAction.toggle,
                      child: _MenuRow(
                        icon: completed
                            ? Icons.undo_rounded
                            : Icons.check_circle_outline_rounded,
                        label: completed ? 'Mark as active' : 'Mark complete',
                      ),
                    ),
                    PopupMenuItem<_TaskAction>(
                      value: _TaskAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete task',
                        destructive: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, _TaskAction action) async {
    switch (action) {
      case _TaskAction.edit:
        await AppRouter.openTaskForm(context, task: task);
        break;
      case _TaskAction.toggle:
        await _toggleTask(context);
        break;
      case _TaskAction.delete:
        final bool confirmed = await showConfirmDialog(
          context,
          title: 'Delete this task?',
          message:
              '"${task.title}" will be removed permanently. This cannot be undone.',
        );
        if (confirmed && context.mounted) {
          await _deleteTask(context);
        }
        break;
    }
  }

  Future<void> _toggleTask(BuildContext context) async {
    if (task.isCompleted) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
    try {
      await context.read<TaskProvider>().toggleCompleted(task);
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Could not update this task. Please try again.',
          isError: true,
        );
      }
    }
  }

  Future<void> _deleteTask(BuildContext context) async {
    HapticFeedback.lightImpact();
    try {
      await context.read<TaskProvider>().deleteTask(task);
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          'Could not delete this task. Please try again.',
          isError: true,
        );
      }
    }
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color color = destructive ? palette.coral : palette.textPrimary;
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
