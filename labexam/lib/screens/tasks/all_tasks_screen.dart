import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import '../../services/task_query_service.dart';
import '../../state/app_navigation_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/common/app_search_field.dart';
import '../../widgets/common/choice_pill.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/gradient_button.dart';
import '../../widgets/common/screen_status.dart';
import '../../widgets/tasks/task_card.dart';
import '../../widgets/tasks/task_filter_sheet.dart';

class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({super.key});

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  final TextEditingController _searchController = TextEditingController();
  TaskCategory? _category;
  TaskSort _sort = TaskSort.dueDate;
  bool _ascending = true;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _category != null ||
      _sort != TaskSort.dueDate ||
      !_ascending ||
      _query.trim().isNotEmpty;

  Future<void> _openFilters() async {
    final TaskFilterResult? result = await showTaskFilterSheet(
      context,
      category: _category,
      sort: _sort,
      ascending: _ascending,
    );
    if (result == null || !mounted) return;
    setState(() {
      _category = result.category;
      _sort = result.sort;
      _ascending = result.ascending;
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _category = null;
      _sort = TaskSort.dueDate;
      _ascending = true;
    });
    context.read<AppNavigationProvider>().setTaskFilter(TaskFilter.all);
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final AppNavigationProvider navigation = context.watch<AppNavigationProvider>();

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
    final TaskFilter filter = navigation.taskFilter;
    final List<Task> filtered = TaskQueryService.apply(
      tasks: tasks,
      filter: filter,
      category: _category,
      query: _query,
      sort: _sort,
      ascending: _ascending,
    );

    final Map<TaskFilter, int> counts = <TaskFilter, int>{
      TaskFilter.all: tasks.length,
      TaskFilter.today: tasks.where((task) => task.isDueToday).length,
      TaskFilter.upcoming: tasks.where((task) => task.isUpcoming).length,
      TaskFilter.completed: tasks.where((task) => task.isCompleted).length,
      TaskFilter.overdue: tasks.where((task) => task.isOverdue).length,
    };

    final List<_TaskGroup> groups = _buildGroups(filtered, filter);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: context.palette.primary,
        onRefresh: provider.retry,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: _HeaderContent(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _buildHeader(context, provider),
                    const SizedBox(height: 18),
                    AppSearchField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 14),
                    _buildStatusFilters(context, filter, counts, navigation),
                    const SizedBox(height: 16),
                    _buildResultsBar(context, filtered.length, filter),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: _HeaderContent(
                  top: 8,
                  child: _buildEmptyState(context, provider, filter),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                sliver: SliverList.builder(
                  itemCount: _flattenedLength(groups),
                  itemBuilder: (context, index) {
                    final _ListEntry entry = _flatten(groups)[index];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: entry.isHeader
                            ? _GroupHeader(
                                title: entry.title!,
                                count: entry.count!,
                              )
                            : Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: TaskCard(task: entry.task!),
                              ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  int _flattenedLength(List<_TaskGroup> groups) {
    int total = 0;
    for (final _TaskGroup group in groups) {
      total += 1 + group.tasks.length;
    }
    if (groups.isNotEmpty) total -= 1;
    return total;
  }

  List<_ListEntry> _flatten(List<_TaskGroup> groups) {
    final List<_ListEntry> entries = <_ListEntry>[];
    for (int index = 0; index < groups.length; index++) {
      final _TaskGroup group = groups[index];
      if (index > 0 || groups.length > 1) {
        entries.add(
          _ListEntry.header(group.title, group.tasks.length),
        );
      }
      entries.addAll(group.tasks.map(_ListEntry.task));
    }
    return entries;
  }

  Widget _buildHeader(BuildContext context, TaskProvider provider) {
    final AppPalette palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'My tasks',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 28,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${provider.pendingCount} active · ${provider.completedCount} completed',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            SoftIconButton(
              icon: Icons.tune_rounded,
              tooltip: 'Filter and sort',
              onTap: _openFilters,
            ),
            if (_category != null ||
                _sort != TaskSort.dueDate ||
                !_ascending)
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.background, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusFilters(
    BuildContext context,
    TaskFilter activeFilter,
    Map<TaskFilter, int> counts,
    AppNavigationProvider navigation,
  ) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          for (int index = 0; index < TaskFilter.values.length; index++) ...<Widget>[
            if (index > 0) const SizedBox(width: 7),
            ChoicePill(
              label: TaskFilter.values[index].label,
              icon: _filterIcon(TaskFilter.values[index]),
              selected: activeFilter == TaskFilter.values[index],
              count: counts[TaskFilter.values[index]],
              compact: true,
              onTap: () =>
                  navigation.setTaskFilter(TaskFilter.values[index]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsBar(
    BuildContext context,
    int resultCount,
    TaskFilter filter,
  ) {
    final AppPalette palette = context.palette;
    final String countLabel = resultCount == 1
        ? '1 task'
        : '$resultCount tasks';
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            _query.trim().isNotEmpty
                ? '$countLabel found'
                : '$countLabel in ${filter.label.toLowerCase()}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 11,
              letterSpacing: 0.1,
            ),
          ),
        ),
        if (_category != null) ...<Widget>[
          GestureDetector(
            onTap: () => setState(() => _category = null),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: <Widget>[
                  Text(
                    _category!.label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.close_rounded,
                    size: 11,
                    color: palette.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        InkWell(
          onTap: _openFilters,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.swap_vert_rounded,
                  size: 14,
                  color: palette.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  _sort.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    TaskProvider provider,
    TaskFilter filter,
  ) {
    if (provider.tasks.isEmpty) {
      return EmptyState(
        title: 'A blank canvas',
        message:
            'You have no tasks yet. Add one and start building a calmer, more intentional day.',
        actionLabel: 'Add a task',
        onAction: () => AppRouter.openTaskForm(context),
      );
    }

    final bool searching = _query.trim().isNotEmpty;
    final String title;
    final String message;
    if (searching) {
      title = 'No matches found';
      message = 'Try a different keyword, or clear your filters to see everything.';
    } else if (filter == TaskFilter.completed) {
      title = 'Nothing checked off yet';
      message = 'Complete a task and it will appear here, ready to celebrate.';
    } else if (filter == TaskFilter.overdue) {
      title = 'No overdue tasks';
      message = 'You are beautifully on top of things. Keep it going.';
    } else if (filter == TaskFilter.upcoming) {
      title = 'The horizon is clear';
      message = 'Tasks with future due dates will show up here.';
    } else if (filter == TaskFilter.today) {
      title = 'A quiet day ahead';
      message = 'Nothing is due today. Add a task or enjoy the breathing room.';
    } else if (_category != null) {
      title = 'No ${_category!.label.toLowerCase()} tasks';
      message = 'Try another category, or add a task to this one.';
    } else {
      title = 'No tasks here';
      message = 'Adjust your filters or add something new.';
    }

    return EmptyState(
      compact: true,
      accent: filter == TaskFilter.overdue
          ? context.palette.mint
          : context.palette.primary,
      title: title,
      message: message,
      actionLabel: _hasFilters ? 'Clear' : 'Add task',
      actionIcon: _hasFilters ? Icons.filter_alt_off_rounded : Icons.add_rounded,
      onAction: _hasFilters
          ? _clearFilters
          : () => AppRouter.openTaskForm(context),
    );
  }

  List<_TaskGroup> _buildGroups(List<Task> filtered, TaskFilter filter) {
    if (filtered.isEmpty) return const <_TaskGroup>[];

    if (_query.trim().isNotEmpty ||
        filter != TaskFilter.all ||
        _sort != TaskSort.dueDate) {
      final String title;
      if (_query.trim().isNotEmpty) {
        title = 'Search results';
      } else {
        title = filter.label;
      }
      return <_TaskGroup>[
        _TaskGroup(title: title, tasks: filtered),
      ];
    }

    final DateTime now = DateTime.now();
    final List<Task> overdue = <Task>[];
    final List<Task> today = <Task>[];
    final List<Task> upcoming = <Task>[];
    final List<Task> noDate = <Task>[];
    final List<Task> completed = <Task>[];

    for (final Task task in filtered) {
      if (task.isCompleted) {
        completed.add(task);
      } else if (task.dueDate == null) {
        noDate.add(task);
      } else if (task.isOverdue) {
        overdue.add(task);
      } else if (AppDateUtils.isSameDay(task.dueDate, now)) {
        today.add(task);
      } else {
        upcoming.add(task);
      }
    }

    completed.sort((a, b) {
      final DateTime aDate = a.completedAt ?? a.updatedAt;
      final DateTime bDate = b.completedAt ?? b.updatedAt;
      return bDate.compareTo(aDate);
    });

    final List<_TaskGroup> groups = <_TaskGroup>[];
    if (overdue.isNotEmpty) {
      groups.add(_TaskGroup(title: 'Overdue', tasks: overdue));
    }
    if (today.isNotEmpty) {
      groups.add(_TaskGroup(title: 'Today', tasks: today));
    }
    if (upcoming.isNotEmpty) {
      groups.add(_TaskGroup(title: 'Upcoming', tasks: upcoming));
    }
    if (noDate.isNotEmpty) {
      groups.add(_TaskGroup(title: 'No due date', tasks: noDate));
    }
    if (completed.isNotEmpty) {
      groups.add(_TaskGroup(title: 'Completed', tasks: completed));
    }
    return groups;
  }

  IconData _filterIcon(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return Icons.grid_view_rounded;
      case TaskFilter.today:
        return Icons.today_rounded;
      case TaskFilter.upcoming:
        return Icons.date_range_rounded;
      case TaskFilter.completed:
        return Icons.check_circle_outline_rounded;
      case TaskFilter.overdue:
        return Icons.error_outline_rounded;
    }
  }
}

class _HeaderContent extends StatelessWidget {
  const _HeaderContent({required this.child, this.top = 10});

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

class _TaskGroup {
  const _TaskGroup({required this.title, required this.tasks});

  final String title;
  final List<Task> tasks;
}

class _ListEntry {
  const _ListEntry.header(this.title, this.count)
    : task = null,
      isHeader = true;

  const _ListEntry.task(this.task)
    : title = null,
      count = null,
      isHeader = false;

  final String? title;
  final int? count;
  final Task? task;
  final bool isHeader;
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color dotColor;
    switch (title) {
      case 'Overdue':
        dotColor = palette.coral;
      case 'Today':
        dotColor = palette.primary;
      case 'Completed':
        dotColor = palette.mint;
      case 'Upcoming':
        dotColor = palette.sky;
      default:
        dotColor = palette.amber;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 3,
            height: 13,
            decoration: BoxDecoration(
              color: dotColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: palette.textSecondary,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
