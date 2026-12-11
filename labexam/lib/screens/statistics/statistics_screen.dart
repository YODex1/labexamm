import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/category_visuals.dart';
import '../../core/utils/date_utils.dart';
import '../../models/productivity_stats.dart';
import '../../models/task_category.dart';
import '../../models/task_priority.dart';
import '../../state/settings_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/progress_ring.dart';
import '../../widgets/common/screen_status.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/stats/activity_bar_chart.dart';
import '../../widgets/stats/priority_donut.dart';

enum _ActivityRange { week, month }

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  _ActivityRange _range = _ActivityRange.week;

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
              'We could not load your productivity data.',
          onRetry: provider.retry,
        ),
      );
    }

    final stats = provider.stats(
      weekStartsMonday: settings.weekStartsMonday,
    );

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
            _StatsContent(child: _buildHeader(context)),
            if (!stats.hasData)
              _StatsContent(
                top: 22,
                child: EmptyState(
                  title: 'No insights yet',
                  message:
                      'Complete a few tasks and this space will fill up with your momentum, patterns, and small wins.',
                  actionLabel: 'Add a task',
                  onAction: () => AppRouter.openTaskForm(context),
                ),
              )
            else ...<Widget>[
              _StatsContent(
                top: 20,
                child: _buildOverviewCard(context, stats),
              ),
              _StatsContent(
                top: 24,
                child: SectionHeader(
                  title: 'Activity',
                  subtitle: 'A quiet measure of your momentum',
                  padding: EdgeInsets.zero,
                ),
              ),
              _StatsContent(
                top: 12,
                child: _buildActivityCard(context, stats),
              ),
              _StatsContent(
                top: 24,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 660) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: _buildCategoryCard(context, stats),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildPriorityCard(context, stats),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: <Widget>[
                        _buildCategoryCard(context, stats),
                        const SizedBox(height: 14),
                        _buildPriorityCard(context, stats),
                      ],
                    );
                  },
                ),
              ),
              _StatsContent(
                top: 24,
                child: _buildHighlights(context, stats),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppPalette palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Insights',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 28,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Patterns, not pressure',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.insights_rounded,
                color: palette.primary,
                size: 22,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard(BuildContext context, ProductivityStats stats) {
    final String headline;
    if (stats.completionRate >= 100) {
      headline = 'Every task, complete.';
    } else if (stats.completionRate >= 70) {
      headline = 'You’re on a roll.';
    } else if (stats.completionRate >= 35) {
      headline = 'Steady progress.';
    } else if (stats.completedTasks > 0) {
      headline = 'Momentum starts here.';
    } else {
      headline = 'Ready when you are.';
    }

    final String summary =
        '${stats.completedTasks} of ${stats.totalTasks} tasks completed.';

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.violetGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.32),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -70,
              right: -50,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.mint.withValues(alpha: 0.1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'OVERVIEW',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                          fontSize: 9.5,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ALL TIME',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 8,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      ProgressRing(
                        value: stats.completionRate / 100,
                        size: 96,
                        strokeWidth: 8,
                        trackColor: Colors.white.withValues(alpha: 0.16),
                        gradientColors: const <Color>[
                          AppColors.mint,
                          Color(0xFFD8CCFF),
                        ],
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '${stats.completionPercent}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                            ),
                            Text(
                              'complete',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 8.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              headline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              summary,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 13,
                                    color: AppColors.mint,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${stats.streakDays} day streak',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Row(
                      children: <Widget>[
                        _OverviewMetric(
                          value: '${stats.completedThisWeek}',
                          label: 'This week',
                        ),
                        _OverviewDivider(),
                        _OverviewMetric(
                          value: '${stats.pendingTasks}',
                          label: 'Pending',
                        ),
                        _OverviewDivider(),
                        _OverviewMetric(
                          value: '${stats.overdueTasks}',
                          label: 'Overdue',
                          emphasize: stats.overdueTasks > 0,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(BuildContext context, ProductivityStats stats) {
    final AppPalette palette = context.palette;
    final List<ChartPoint> points = _range == _ActivityRange.week
        ? stats.last7Days
        : stats.last4Weeks;
    final int totalInRange = points.fold<int>(
      0,
      (sum, point) => sum + point.value,
    );
    ChartPoint? best;
    for (final ChartPoint point in points) {
      if (point.value == 0) continue;
      if (best == null || point.value > best.value) best = point;
    }

    final String insight;
    if (best == null) {
      insight = 'Complete a task to start seeing your rhythm here.';
    } else {
      final String label = _range == _ActivityRange.week
          ? AppDateUtils.weekdayLong(best.date ?? DateTime.now())
          : 'The week of ${best.label}';
      insight =
          '$label was your most productive, with ${best.value} ${best.value == 1 ? 'task' : 'tasks'} completed.';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.shadow,
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Completed tasks',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$totalInRange ${totalInRange == 1 ? 'task' : 'tasks'} in the last '
                      '${_range == _ActivityRange.week ? '7 days' : '4 weeks'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _RangeToggle(
                range: _range,
                onChanged: (range) => setState(() => _range = range),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ActivityBarChart(points: points),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: palette.amberSoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: palette.amber,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    insight,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                      fontSize: 10.5,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, ProductivityStats stats) {
    final AppPalette palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'By category',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Where your focus lives',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 18),
          ...TaskCategory.values.map((category) {
            final int total = stats.categoryTotals[category] ?? 0;
            final int completed = stats.categoryCompleted[category] ?? 0;
            final double ratio = total == 0 ? 0 : completed / total;
            final visuals = category.visuals(context);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: visuals.softColor,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          visuals.icon,
                          size: 15,
                          color: visuals.color,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          category.label,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Text(
                        '$completed/$total',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: total == 0
                              ? palette.textSecondary
                              : visuals.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 750),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox(
                          height: 6,
                          child: Stack(
                            children: <Widget>[
                              Container(color: palette.track),
                              FractionallySizedBox(
                                widthFactor: value.clamp(0.0, 1.0),
                                child: Container(color: visuals.color),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPriorityCard(BuildContext context, ProductivityStats stats) {
    final AppPalette palette = context.palette;
    final int total = stats.priorityTotals.values.fold<int>(
      0,
      (sum, value) => sum + value,
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Priority mix',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'How urgent things feel',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 10.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              PriorityDonut(counts: stats.priorityTotals, size: 124),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: TaskPriority.values.reversed.map((priority) {
                    final int count = stats.priorityTotals[priority] ?? 0;
                    final double percent = total == 0 ? 0 : count / total * 100;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: priority.color(palette),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              priority.label,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: palette.textSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          Text(
                            '$count',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: palette.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: 32,
                            child: Text(
                              '${percent.round()}%',
                              textAlign: TextAlign.right,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: palette.textSecondary,
                                    fontSize: 9.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights(BuildContext context, ProductivityStats stats) {
    final AppPalette palette = context.palette;
    final int activeDays = math.max(1, stats.last7Days.where((point) => point.value > 0).length);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Highlights',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _HighlightTile(
                  icon: Icons.emoji_events_outlined,
                  accent: palette.amber,
                  label: 'Best day',
                  value: stats.bestDayCount == 0
                      ? '—'
                      : stats.bestDayLabel,
                  footnote: stats.bestDayCount == 0
                      ? 'Awaiting your first win'
                      : '${stats.bestDayCount} tasks completed',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HighlightTile(
                  icon: Icons.bolt_rounded,
                  accent: palette.mint,
                  label: 'Active days',
                  value: '$activeDays/7',
                  footnote: 'This week',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _HighlightTile(
                  icon: Icons.check_circle_outline_rounded,
                  accent: palette.primary,
                  label: 'Completed',
                  value: '${stats.completedTasks}',
                  footnote: 'All time',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HighlightTile(
                  icon: Icons.error_outline_rounded,
                  accent: palette.coral,
                  label: 'Overdue',
                  value: '${stats.overdueTasks}',
                  footnote: stats.overdueTasks == 0
                      ? 'Nothing slipping'
                      : 'Worth a look',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.child, this.top = 0});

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

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({
    required this.value,
    required this.label,
    this.emphasize = false,
  });

  final String value;
  final String label;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              color: emphasize ? const Color(0xFFFFC2CC) : Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              height: 1.1,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.58),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white.withValues(alpha: 0.13),
    );
  }
}

class _RangeToggle extends StatelessWidget {
  const _RangeToggle({required this.range, required this.onChanged});

  final _ActivityRange range;
  final ValueChanged<_ActivityRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _RangeButton(
            label: 'Week',
            selected: range == _ActivityRange.week,
            onTap: () => onChanged(_ActivityRange.week),
          ),
          _RangeButton(
            label: 'Month',
            selected: range == _ActivityRange.month,
            onTap: () => onChanged(_ActivityRange.month),
          ),
        ],
      ),
    );
  }
}

class _RangeButton extends StatelessWidget {
  const _RangeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? palette.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: palette.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? palette.primary : palette.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.footnote,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 8.5,
            ),
          ),
        ],
      ),
    );
  }
}
