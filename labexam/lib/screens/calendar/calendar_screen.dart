import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../core/utils/date_utils.dart';
import '../../models/task.dart';
import '../../state/settings_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/screen_status.dart';
import '../../widgets/tasks/task_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;
  int _slideDirection = 1;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month, 1);
    _selectedDate = AppDateUtils.dateOnly(now);
  }

  void _changeMonth(int delta) {
    final DateTime next = AppDateUtils.addMonths(_visibleMonth, delta);
    final DateTime now = DateTime.now();
    setState(() {
      _slideDirection = delta;
      _visibleMonth = next;
      _selectedDate = AppDateUtils.isSameMonth(next, now)
          ? AppDateUtils.dateOnly(now)
          : DateTime(next.year, next.month, 1);
    });
  }

  void _goToToday() {
    final DateTime now = DateTime.now();
    setState(() {
      _visibleMonth = DateTime(now.year, now.month, 1);
      _selectedDate = AppDateUtils.dateOnly(now);
      _slideDirection = 1;
    });
    HapticFeedback.selectionClick();
  }

  void _selectDate(DateTime date) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDate = AppDateUtils.dateOnly(date);
      if (!AppDateUtils.isSameMonth(_visibleMonth, date)) {
        _slideDirection = date.isAfter(_visibleMonth) ? 1 : -1;
        _visibleMonth = DateTime(date.year, date.month, 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final SettingsProvider settings = context.watch<SettingsProvider>();

    if (provider.isLoading && provider.tasks.isEmpty) {
      return const SafeArea(child: LoadingView());
    }
    if (provider.hasError && provider.tasks.isEmpty) {
      return SafeArea(
        child: ErrorView(
          message:
              provider.errorMessage ??
              'We could not load your calendar right now.',
          onRetry: provider.retry,
        ),
      );
    }

    final Map<DateTime, List<Task>> tasksByDay = <DateTime, List<Task>>{};
    for (final Task task in provider.tasks) {
      if (task.dueDate == null) continue;
      final DateTime day = AppDateUtils.dateOnly(task.dueDate!);
      tasksByDay.putIfAbsent(day, () => <Task>[]).add(task);
    }
    for (final List<Task> dayTasks in tasksByDay.values) {
      dayTasks.sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
    }

    final List<Task> selectedTasks =
        tasksByDay[_selectedDate] ?? const <Task>[];
    final List<Task> monthTasks = tasksByDay.entries
        .where((entry) => AppDateUtils.isSameMonth(entry.key, _visibleMonth))
        .expand((entry) => entry.value)
        .toList();
    final int monthCompleted = monthTasks
        .where((task) => task.isCompleted)
        .length;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: context.palette.primary,
        onRefresh: provider.retry,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: 10, bottom: 150),
          children: <Widget>[
            _CalendarContent(child: _buildHeader(context)),
            _CalendarContent(
              top: 18,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: _buildCalendarCard(
                    context,
                    tasksByDay,
                    settings.weekStartsMonday,
                    monthTasks.length,
                    monthCompleted,
                  ),
                ),
              ),
            ),
            _CalendarContent(
              top: 24,
              child: _buildAgendaHeader(context, selectedTasks),
            ),
            if (selectedTasks.isEmpty)
              _CalendarContent(
                child: EmptyState(
                  compact: true,
                  title: 'Nothing planned for this day',
                  message:
                      'A little white space is good. Add a task if something needs doing.',
                  actionLabel: 'Add',
                  onAction: () => AppRouter.openTaskForm(
                    context,
                    initialDate: _selectedDate,
                  ),
                ),
              )
            else
              _CalendarContent(
                top: 4,
                child: Column(
                  children: selectedTasks
                      .map(
                        (task) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TaskCard(task: task),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppPalette palette = context.palette;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Calendar',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'See your month at a glance',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: palette.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _goToToday,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.today_rounded,
                    size: 16,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Today',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard(
    BuildContext context,
    Map<DateTime, List<Task>> tasksByDay,
    bool weekStartsMonday,
    int monthTaskCount,
    int monthCompletedCount,
  ) {
    final AppPalette palette = context.palette;
    final DateTime gridStart = AppDateUtils.gridStart(
      _visibleMonth,
      weekStartsMonday: weekStartsMonday,
    );
    final List<String> weekdayLabels = weekStartsMonday
        ? const <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : const <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.shadow,
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppDateUtils.monthYear(_visibleMonth),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap a day to see its agenda',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                _MonthArrow(
                  icon: Icons.chevron_left_rounded,
                  onTap: () => _changeMonth(-1),
                ),
                const SizedBox(width: 6),
                _MonthArrow(
                  icon: Icons.chevron_right_rounded,
                  onTap: () => _changeMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: weekdayLabels
                  .map(
                    (label) => Expanded(
                      child: Center(
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: palette.textSecondary,
                                fontSize: 9.5,
                                letterSpacing: 0.4,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: (details) {
                final double velocity = details.primaryVelocity ?? 0;
                if (velocity < -150) {
                  _changeMonth(1);
                } else if (velocity > 150) {
                  _changeMonth(-1);
                }
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final Animation<Offset> offset = Tween<Offset>(
                    begin: Offset(0.04 * _slideDirection, 0),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: offset, child: child),
                  );
                },
                child: GridView.builder(
                  key: ValueKey<String>(
                    '${_visibleMonth.year}-${_visibleMonth.month}',
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        childAspectRatio: 0.82,
                        mainAxisSpacing: 2,
                        crossAxisSpacing: 1,
                      ),
                  itemCount: 42,
                  itemBuilder: (context, index) {
                    final DateTime date = gridStart.add(
                      Duration(days: index),
                    );
                    final bool inMonth = AppDateUtils.isSameMonth(
                      date,
                      _visibleMonth,
                    );
                    final bool selected = AppDateUtils.isSameDay(
                      date,
                      _selectedDate,
                    );
                    final bool isToday = AppDateUtils.isSameDay(
                      date,
                      DateTime.now(),
                    );
                    final List<Task> dayTasks =
                        tasksByDay[date] ?? const <Task>[];
                    return _DayCell(
                      date: date,
                      inMonth: inMonth,
                      selected: selected,
                      isToday: isToday,
                      tasks: dayTasks,
                      onTap: () => _selectDate(date),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: palette.border),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 15,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        monthTaskCount == 1
                            ? '1 task this month'
                            : '$monthTaskCount tasks this month',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: monthTaskCount == 0
                              ? 0
                              : monthCompletedCount / monthTaskCount,
                          minHeight: 4,
                          backgroundColor: palette.track,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            palette.mint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$monthCompletedCount/${monthTaskCount}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.mint,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgendaHeader(BuildContext context, List<Task> tasks) {
    final AppPalette palette = context.palette;
    final bool isToday = AppDateUtils.isSameDay(_selectedDate, DateTime.now());
    final int completed = tasks.where((task) => task.isCompleted).length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      AppDateUtils.fullDate(_selectedDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                      ),
                    ),
                  ),
                  if (isToday) ...<Widget>[
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.primarySoft,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        'TODAY',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.primary,
                          fontSize: 8,
                          letterSpacing: 0.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                tasks.isEmpty
                    ? 'No tasks scheduled'
                    : '$completed of ${tasks.length} completed',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: () =>
              AppRouter.openTaskForm(context, initialDate: _selectedDate),
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text(
            'Add',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Material(
      color: palette.surfaceAlt,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 21, color: palette.textPrimary),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.selected,
    required this.isToday,
    required this.tasks,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool selected;
  final bool isToday;
  final List<Task> tasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final List<Task> active = tasks.where((task) => !task.isCompleted).toList();
    final bool allCompleted =
        tasks.isNotEmpty && tasks.every((task) => task.isCompleted);
    final Color textColor = selected
        ? Colors.white
        : !inMonth
        ? palette.textSecondary.withValues(alpha: 0.38)
        : palette.textPrimary;

    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFF7C5CFF), Color(0xFF5D3BEB)],
                    )
                  : null,
              color: selected ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
              border: isToday && !selected
                  ? Border.all(
                      color: palette.primary.withValues(alpha: 0.55),
                      width: 1.2,
                    )
                  : null,
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${date.day}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: isToday || selected
                        ? FontWeight.w800
                        : FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _buildDots(
                      context,
                      active: active,
                      allCompleted: allCompleted,
                      show: inMonth,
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

  List<Widget> _buildDots(
    BuildContext context, {
    required List<Task> active,
    required bool allCompleted,
    required bool show,
  }) {
    if (tasks.isEmpty || !show) return const <Widget>[];
    final AppPalette palette = context.palette;
    final Color dotColor = selected ? Colors.white : palette.mint;
    if (allCompleted) {
      return <Widget>[
        Container(
          width: 4.5,
          height: 4.5,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
      ];
    }
    return active
        .take(3)
        .map(
          (task) => Container(
            width: 4.5,
            height: 4.5,
            margin: const EdgeInsets.symmetric(horizontal: 0.8),
            decoration: BoxDecoration(
              color: selected
                  ? Colors.white.withValues(alpha: 0.9)
                  : task.priority.color(palette),
              shape: BoxShape.circle,
            ),
          ),
        )
        .toList();
  }
}

class _CalendarContent extends StatelessWidget {
  const _CalendarContent({required this.child, this.top = 0});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 0),
          child: child,
        ),
      ),
    );
  }
}
