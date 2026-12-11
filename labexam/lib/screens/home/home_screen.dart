import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../core/utils/date_utils.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import '../../services/stats_service.dart';
import '../../services/task_query_service.dart';
import '../../state/app_navigation_provider.dart';
import '../../state/settings_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/common/choice_pill.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/screen_status.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/dashboard/hero_card.dart';
import '../../widgets/tasks/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskCategory? _selectedCategory;
  late DateTime _now;
  Timer? _dayTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _dayTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    super.dispose();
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
              'We could not load your tasks right now.',
          onRetry: provider.retry,
        ),
      );
    }

    final List<Task> tasks = provider.tasks;
    final stats = provider.stats(
      weekStartsMonday: settings.weekStartsMonday,
    );
    final List<Task> todayAll = StatsService.todayFocus(tasks);
    final List<Task> todayVisible = _selectedCategory == null
        ? todayAll
        : todayAll
              .where((task) => task.category == _selectedCategory)
              .toList(growable: false);
    final int completedToday = todayAll
        .where((task) => task.isCompleted)
        .length;

    final DateTime today = AppDateUtils.dateOnly(_now);
    final List<Task> upcoming = tasks
        .where((task) {
          final bool categoryMatch =
              _selectedCategory == null || task.category == _selectedCategory;
          return categoryMatch &&
              !task.isCompleted &&
              task.dueDate != null &&
              AppDateUtils.dateOnly(task.dueDate!).isAfter(today);
        })
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    final int visibleOverdue = tasks.where((task) {
      return task.isOverdue &&
          (_selectedCategory == null || task.category == _selectedCategory);
    }).length;

    final bool hasNoTasks = tasks.isEmpty;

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
            _Content(child: _buildHeader(context, settings)),
            _Content(
              top: 20,
              child: DashboardHero(
                completedToday: completedToday,
                totalToday: todayAll.length,
                overdue: stats.overdueTasks,
                pendingTotal: stats.pendingTasks,
              ),
            ),
            if (hasNoTasks)
              _Content(
                top: 24,
                child: EmptyState(
                  title: 'Your day starts here',
                  message:
                      'Add your first task, give it a time and a little priority. TaskMate will keep everything in one calm place.',
                  actionLabel: 'Add your first task',
                  onAction: () => AppRouter.openTaskForm(
                    context,
                    initialDate: _now,
                  ),
                ),
              )
            else ...<Widget>[
              _Content(
                top: 20,
                child: SizedBox(
                  height: 142,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: StatCard(
                          label: 'Due today',
                          value: '${stats.dueTodayTasks}',
                          icon: Icons.today_rounded,
                          accent: context.palette.primary,
                          footnote: '$completedToday completed',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: StatCard(
                          label: 'Overdue',
                          value: '${stats.overdueTasks}',
                          icon: Icons.history_rounded,
                          accent: context.palette.coral,
                          footnote: stats.overdueTasks == 0
                              ? 'All caught up'
                              : 'Needs attention',
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: StatCard(
                          label: 'Streak',
                          value: '${stats.streakDays}d',
                          icon: Icons.local_fire_department_rounded,
                          accent: context.palette.amber,
                          footnote: stats.streakDays == 0
                              ? 'Start today'
                              : 'Keep the rhythm',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _Content(top: 22, child: _buildCategoryFilters(context)),
              if (visibleOverdue > 0) ...<Widget>[
                const SizedBox(height: 16),
                _Content(
                  child: _OverdueBanner(
                    count: visibleOverdue,
                    onTap: () => context
                        .read<AppNavigationProvider>()
                        .openTasks(TaskFilter.overdue),
                  ),
                ),
              ],
              _Content(
                top: 26,
                child: SectionHeader(
                  title: "Today's tasks",
                  subtitle:
                      '${todayVisible.where((task) => task.isCompleted).length} of ${todayVisible.length} completed',
                  actionLabel: 'View all',
                  onAction: () => context
                      .read<AppNavigationProvider>()
                      .openTasks(TaskFilter.today),
                ),
              ),
              if (todayVisible.isEmpty)
                _Content(
                  child: EmptyState(
                    compact: true,
                    title: _selectedCategory == null
                        ? 'Nothing on today’s plate'
                        : 'No ${_selectedCategory!.label.toLowerCase()} tasks today',
                    message: _selectedCategory == null
                        ? 'A calm day. Add a task when something comes up.'
                        : 'Switch categories or add something new.',
                    actionLabel: 'Add',
                    onAction: () => AppRouter.openTaskForm(
                      context,
                      initialDate: _now,
                    ),
                  ),
                )
              else
                _Content(
                  child: Column(
                    children: todayVisible
                        .take(4)
                        .map(
                          (task) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TaskCard(task: task, showDate: false),
                          ),
                        )
                        .toList(),
                  ),
                ),
              if (todayVisible.length > 4)
                _Content(
                  top: 2,
                  child: TextButton.icon(
                    onPressed: () => context
                        .read<AppNavigationProvider>()
                        .openTasks(TaskFilter.today),
                    icon: const Icon(Icons.unfold_more_rounded, size: 17),
                    label: Text(
                      'See ${todayVisible.length - 4} more today',
                    ),
                  ),
                ),
              if (upcoming.isNotEmpty) ...<Widget>[
                _Content(
                  top: 26,
                  child: SectionHeader(
                    title: 'Coming up',
                    subtitle: 'A look at what’s next',
                    actionLabel: 'View all',
                    onAction: () => context
                        .read<AppNavigationProvider>()
                        .openTasks(TaskFilter.upcoming),
                  ),
                ),
                _Content(
                  child: Column(
                    children: upcoming
                        .take(3)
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
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SettingsProvider settings) {
    final AppPalette palette = context.palette;
    final String greeting = AppDateUtils.greeting(_now);
    final String name = settings.displayName;
    final String initial = name.trim().isEmpty
        ? 'T'
        : name.trim().substring(0, 1).toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$greeting,',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  fontSize: 12.5,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  letterSpacing: -0.8,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 12,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${AppDateUtils.fullDate(_now)}, ${_now.year}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => context.read<AppNavigationProvider>().selectTab(4),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF8B6CFF), Color(0xFF5D3BEB)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 3),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.24),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.border),
                  ),
                  child: Icon(
                    Icons.settings_rounded,
                    size: 11,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters(BuildContext context) {
    final TaskProvider provider = context.read<TaskProvider>();
    final Map<TaskCategory, int> counts = <TaskCategory, int>{
      for (final TaskCategory category in TaskCategory.values)
        category: provider.tasks
            .where((task) => !task.isCompleted && task.category == category)
            .length,
    };
    final int pending = provider.pendingCount;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          ChoicePill(
            label: 'All',
            icon: Icons.grid_view_rounded,
            selected: _selectedCategory == null,
            count: pending,
            onTap: () => setState(() => _selectedCategory = null),
          ),
          for (final TaskCategory category in TaskCategory.values) ...<Widget>[
            const SizedBox(width: 8),
            ChoicePill(
              label: category.label,
              icon: category.visuals(context).icon,
              selected: _selectedCategory == category,
              count: counts[category],
              onTap: () => setState(() {
                _selectedCategory = _selectedCategory == category
                    ? null
                    : category;
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.child, this.top = 0});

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

class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            color: palette.coralSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: palette.coral.withValues(alpha: 0.24),
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.coral.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notification_important_rounded,
                  color: palette.coral,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      count == 1
                          ? '1 task needs a little attention'
                          : '$count tasks need a little attention',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: palette.coral,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reschedule or finish them to stay on track.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.coral.withValues(alpha: 0.8),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: palette.coral,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: const Text('Review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
