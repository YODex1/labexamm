import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/task_form_outcome.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../core/utils/date_utils.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import '../../models/task_priority.dart';
import '../../services/notification_service.dart';
import '../../state/settings_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/gradient_button.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.task, this.initialDate});

  final Task? task;
  final DateTime? initialDate;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  static const List<int> _reminderOptions = <int>[0, 10, 30, 60, 1440];

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  final FocusNode _titleFocus = FocusNode();

  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _dueDate;
  TimeOfDay _dueTime = const TimeOfDay(hour: 9, minute: 0);
  bool _reminderEnabled = false;
  int _reminderOffset = 0;

  bool _isSaving = false;
  bool _dirty = false;
  bool _allowPop = false;
  bool _titleError = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final Task? task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '');
    _category = task?.category ?? TaskCategory.others;
    _priority = task?.priority ?? TaskPriority.medium;

    if (task != null) {
      _dueDate = task.dueDate;
      if (task.dueDate != null) {
        _dueTime = TimeOfDay.fromDateTime(task.dueDate!);
      }
      if (task.reminderAt != null && task.dueDate != null) {
        _reminderEnabled = true;
        final int minutes =
            task.dueDate!.difference(task.reminderAt!).inMinutes;
        _reminderOffset = _nearestOffset(minutes);
      }
    } else if (widget.initialDate != null) {
      _dueDate = AppDateUtils.dateOnly(widget.initialDate!);
      final DateTime date = widget.initialDate!;
      _dueTime =
          date.hour == 0 && date.minute == 0
              ? const TimeOfDay(hour: 9, minute: 0)
              : TimeOfDay.fromDateTime(date);
    }

    _titleController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isEditing) _titleFocus.requestFocus();
    });
  }

  int _nearestOffset(int minutes) {
    int best = _reminderOptions.first;
    int bestDistance = (minutes - best).abs();
    for (final int option in _reminderOptions) {
      final int distance = (minutes - option).abs();
      if (distance < bestDistance) {
        best = option;
        bestDistance = distance;
      }
    }
    return best;
  }

  void _onTextChanged() {
    if (!_dirty) setState(() => _dirty = true);
    if (_titleError && _titleController.text.trim().isNotEmpty) {
      setState(() => _titleError = false);
    }
  }

  void _markDirty() {
    if (_dirty) return;
    setState(() => _dirty = true);
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onTextChanged)
      ..dispose();
    _descriptionController
      ..removeListener(_onTextChanged)
      ..dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  DateTime? get _combinedDueDate {
    final DateTime? date = _dueDate;
    if (date == null) return null;
    return DateTime(
      date.year,
      date.month,
      date.day,
      _dueTime.hour,
      _dueTime.minute,
    );
  }

  DateTime? get _computedReminderAt {
    if (!_reminderEnabled) return null;
    final DateTime? due = _combinedDueDate;
    if (due == null) return null;
    return due.subtract(Duration(minutes: _reminderOffset));
  }

  void _setQuickDate(DateTime date) {
    HapticFeedback.selectionClick();
    setState(() {
      _dueDate = AppDateUtils.dateOnly(date);
      _dirty = true;
    });
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 10),
      helpText: 'Select a due date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueDate = AppDateUtils.dateOnly(picked);
      _dirty = true;
    });
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    if (_dueDate == null) {
      await _pickDate();
      if (_dueDate == null) return;
    }
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
      helpText: 'Select a time',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueTime = picked;
      _dirty = true;
    });
  }

  void _clearSchedule() {
    setState(() {
      _dueDate = null;
      _reminderEnabled = false;
      _reminderOffset = 0;
      _dirty = true;
    });
  }

  Future<void> _toggleReminder(bool value) async {
    if (!value) {
      setState(() {
        _reminderEnabled = false;
        _dirty = true;
      });
      return;
    }

    final SettingsProvider settings = context.read<SettingsProvider>();
    if (!settings.notificationsEnabled) {
      showAppSnackBar(
        context,
        'Notifications are paused. Enable them in Settings first.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    if (_dueDate == null) {
      final DateTime now = DateTime.now();
      setState(() {
        _dueDate = AppDateUtils.dateOnly(now);
        _dueTime = TimeOfDay(hour: (now.hour + 1) % 24, minute: 0);
        _dirty = true;
      });
    }

    final int? selected = await _showReminderSheet();
    if (selected == null || !mounted) return;

    await NotificationService.instance.requestPermissions();
    if (!mounted) return;

    setState(() {
      _reminderEnabled = true;
      _reminderOffset = selected;
      _dirty = true;
    });
  }

  Future<int?> _showReminderSheet() {
    final AppPalette palette = context.palette;
    return showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 2, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Remind me',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose when TaskMate should nudge you.',
                  style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ..._reminderOptions.map((minutes) {
                  final bool selected = _reminderOffset == minutes;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Material(
                      color: selected ? palette.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(sheetContext).pop(minutes),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                minutes == 0
                                    ? Icons.notifications_active_outlined
                                    : Icons.schedule_rounded,
                                size: 20,
                                color: selected
                                    ? palette.primary
                                    : palette.textSecondary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  AppDateUtils.reminderOffsetLabel(minutes),
                                  style: Theme.of(sheetContext)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: palette.primary,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleClose() async {
    await Navigator.of(context).maybePop();
  }

  Future<void> _confirmDiscard() async {
    final bool discard = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Your edits to this task have not been saved yet.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      icon: Icons.close_rounded,
    );
    if (!discard || !mounted) return;
    setState(() => _allowPop = true);
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = true);
      _titleFocus.requestFocus();
      HapticFeedback.mediumImpact();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final DateTime now = DateTime.now();
    final DateTime? due = _combinedDueDate;
    final DateTime? reminder = _computedReminderAt;

    try {
      final TaskProvider provider = context.read<TaskProvider>();
      TaskFormOutcome outcome;
      if (_isEditing) {
        final Task updated = widget.task!.copyWith(
          title: title,
          description: _descriptionController.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: due,
          reminderAt: reminder,
          updatedAt: now,
        );
        await provider.updateTask(updated);
        outcome = TaskFormOutcome.updated;
      } else {
        final Task task = Task(
          title: title,
          description: _descriptionController.text.trim(),
          category: _category,
          priority: _priority,
          dueDate: due,
          reminderAt: reminder,
          createdAt: now,
          updatedAt: now,
        );
        await provider.addTask(task);
        outcome = TaskFormOutcome.created;
      }

      if (!mounted) return;
      setState(() => _allowPop = true);
      Navigator.of(context).pop(outcome);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Could not save this task. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete this task?',
      message:
          '"${widget.task!.title}" will be removed permanently. This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    try {
      await context.read<TaskProvider>().deleteTask(widget.task!);
      if (!mounted) return;
      setState(() => _allowPop = true);
      Navigator.of(context).pop(TaskFormOutcome.deleted);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Could not delete this task. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final DateTime now = DateTime.now();
    final bool reminderInPast =
        _computedReminderAt != null && _computedReminderAt!.isBefore(now);

    return PopScope<TaskFormOutcome>(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (!_dirty) {
          setState(() => _allowPop = true);
          Navigator.of(context).pop();
          return;
        }
        await _confirmDiscard();
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: <Color>[
                palette.primary.withValues(alpha: 0.07),
                palette.background.withValues(alpha: 0),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildTitleField(context),
                            const SizedBox(height: 16),
                            _buildDescriptionField(context),
                            const SizedBox(height: 26),
                            _buildLabel(context, 'Category'),
                            const SizedBox(height: 12),
                            _buildCategoryGrid(context),
                            const SizedBox(height: 26),
                            _buildLabel(context, 'Priority'),
                            const SizedBox(height: 12),
                            _buildPriorityRow(context),
                            const SizedBox(height: 26),
                            _buildLabel(context, 'Schedule'),
                            const SizedBox(height: 12),
                            _buildScheduleCard(context),
                            if (_reminderEnabled && reminderInPast) ...<Widget>[
                              const SizedBox(height: 10),
                              _InfoBanner(
                                icon: Icons.info_outline_rounded,
                                message:
                                    'This reminder time has passed, so no notification will be sent. You can still save the task.',
                                color: palette.amber,
                                background: palette.amberSoft,
                              ),
                            ],
                            const SizedBox(height: 28),
                            GradientButton(
                              label: _isEditing ? 'Save changes' : 'Create task',
                              icon: Icons.check_rounded,
                              isLoading: _isSaving,
                              onPressed: _isSaving ? null : _save,
                            ),
                            if (_isEditing) ...<Widget>[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _isSaving ? null : _delete,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: palette.coral,
                                    side: BorderSide(
                                      color: palette.coral.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                  ),
                                  label: const Text('Delete task'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppPalette palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Row(
            children: <Widget>[
              SoftIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Close',
                onTap: _handleClose,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _isEditing ? 'Edit task' : 'New task',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      _isEditing
                          ? 'Fine-tune the details'
                          : 'Turn an intention into a plan',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GradientButton(
                label: _isEditing ? 'Save' : 'Add',
                height: 46,
                expand: false,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField(BuildContext context) {
    final AppPalette palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildLabel(context, 'Task title'),
        const SizedBox(height: 10),
        TextField(
          controller: _titleController,
          focusNode: _titleFocus,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          maxLines: 2,
          minLines: 1,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: 'What needs to get done?',
            errorText: _titleError ? 'Give your task a title' : null,
            filled: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 17,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: _titleError ? palette.coral : palette.border,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: _titleError ? palette.coral : palette.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: palette.primary, width: 1.6),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField(BuildContext context) {
    final AppPalette palette = context.palette;
    return TextField(
      controller: _descriptionController,
      textCapitalization: TextCapitalization.sentences,
      minLines: 3,
      maxLines: 5,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Add notes, context, or a small checklist…',
        filled: true,
        fillColor: palette.surface,
        contentPadding: const EdgeInsets.all(18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.border),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: palette.border),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String label) {
    final AppPalette palette = context.palette;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: palette.textSecondary,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildCategoryGrid(BuildContext context) {
    final AppPalette palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 10;
        final double itemWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: TaskCategory.values.map((category) {
            final bool selected = _category == category;
            final CategoryVisuals visuals = category.visuals(context);
            return SizedBox(
              width: itemWidth,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _category = category;
                      _dirty = true;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? visuals.softColor
                          : palette.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? visuals.color : palette.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: selected
                                ? visuals.color.withValues(alpha: 0.16)
                                : palette.surfaceAlt,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            visuals.icon,
                            size: 17,
                            color: selected
                                ? visuals.color
                                : palette.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  fontSize: 13,
                                  color: selected
                                      ? visuals.color
                                      : palette.textPrimary,
                                ),
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 17,
                            color: visuals.color,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPriorityRow(BuildContext context) {
    final AppPalette palette = context.palette;
    return Row(
      children: TaskPriority.values.map((priority) {
        final bool selected = _priority == priority;
        final Color color = priority.color(palette);
        final bool isLast = priority == TaskPriority.values.last;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _priority = priority;
                    _dirty = true;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: selected ? priority.softColor(palette) : palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? color : palette.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        priority == TaskPriority.high
                            ? Icons.flag_rounded
                            : priority == TaskPriority.medium
                            ? Icons.label_important_outline_rounded
                            : Icons.bookmark_border_rounded,
                        size: 19,
                        color: selected ? color : palette.textSecondary,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        priority.label,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: selected ? color : palette.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
    final AppPalette palette = context.palette;
    final DateTime? due = _combinedDueDate;
    final bool reminderPast = _computedReminderAt != null &&
        _computedReminderAt!.isBefore(DateTime.now());

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: <Widget>[
          _ScheduleRow(
            icon: Icons.calendar_today_rounded,
            iconColor: palette.primary,
            iconBackground: palette.primarySoft,
            label: 'Due date',
            value: _dueDate == null
                ? 'No date set'
                : '${AppDateUtils.dueLabel(_dueDate!)} · ${AppDateUtils.weekdayLong(_dueDate!)}',
            onTap: _pickDate,
            trailing: _dueDate == null
                ? const Icon(Icons.add_rounded, size: 18)
                : null,
          ),
          if (_dueDate != null) ...<Widget>[
            Divider(height: 1, indent: 66, color: palette.border),
            _ScheduleRow(
              icon: Icons.access_time_rounded,
              iconColor: palette.sky,
              iconBackground: palette.skySoft,
              label: 'Time',
              value: AppDateUtils.timeOfDay(context, _dueTime),
              onTap: _pickTime,
            ),
          ],
          if (_dueDate == null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(66, 0, 16, 14),
              child: Row(
                children: <Widget>[
                  _QuickDateChip(
                    label: 'Today',
                    onTap: () => _setQuickDate(DateTime.now()),
                  ),
                  const SizedBox(width: 8),
                  _QuickDateChip(
                    label: 'Tomorrow',
                    onTap: () => _setQuickDate(
                      DateTime.now().add(const Duration(days: 1)),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Divider(height: 1, indent: 66, color: palette.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _reminderEnabled
                        ? palette.mintSoft
                        : palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _reminderEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    size: 19,
                    color: _reminderEnabled
                        ? palette.mint
                        : palette.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Reminder',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        _reminderEnabled
                            ? reminderPast
                                  ? 'Time has passed · not scheduled'
                                  : AppDateUtils.reminderOffsetLabel(
                                      _reminderOffset,
                                    )
                            : 'Get a gentle nudge',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: reminderPast && _reminderEnabled
                              ? palette.coral
                              : palette.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _reminderEnabled,
                  onChanged: _toggleReminder,
                ),
              ],
            ),
          ),
          if (_dueDate != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(66, 0, 16, 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      due == null
                          ? 'Add a due date to schedule this task.'
                          : 'Scheduled for ${AppDateUtils.dueWithTime(due)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _clearSchedule,
                    style: TextButton.styleFrom(
                      foregroundColor: palette.textSecondary,
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: palette.textSecondary,
                    size: 20,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  const _QuickDateChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Material(
      color: palette.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.message,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String message;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
