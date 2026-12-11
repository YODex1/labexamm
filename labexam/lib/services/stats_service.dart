import '../core/utils/date_utils.dart';
import '../models/productivity_stats.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import '../models/task_priority.dart';

abstract final class StatsService {
  static ProductivityStats build(
    List<Task> tasks, {
    bool weekStartsMonday = true,
    DateTime? reference,
  }) {
    final DateTime now = reference ?? DateTime.now();
    final DateTime today = AppDateUtils.dateOnly(now);

    int completed = 0;
    int overdue = 0;
    int dueToday = 0;
    int completedToday = 0;
    int upcoming = 0;

    final Map<TaskCategory, int> categoryTotals = {
      for (final TaskCategory category in TaskCategory.values) category: 0,
    };
    final Map<TaskCategory, int> categoryCompleted = {
      for (final TaskCategory category in TaskCategory.values) category: 0,
    };
    final Map<TaskPriority, int> priorityTotals = {
      for (final TaskPriority priority in TaskPriority.values) priority: 0,
    };

    final Set<DateTime> completedDays = <DateTime>{};

    for (final Task task in tasks) {
      final DateTime? completedAt = task.completedAt;
      if (task.isCompleted) {
        completed++;
        categoryCompleted[task.category] =
            (categoryCompleted[task.category] ?? 0) + 1;
        if (completedAt != null) {
          completedDays.add(AppDateUtils.dateOnly(completedAt));
          if (AppDateUtils.isSameDay(completedAt, today)) {
            completedToday++;
          }
        }
      } else {
        if (task.isOverdue) overdue++;
        if (task.dueDate != null &&
            AppDateUtils.dateOnly(task.dueDate!).isAfter(today)) {
          upcoming++;
        }
      }

      if (task.dueDate != null && AppDateUtils.isSameDay(task.dueDate, today)) {
        dueToday++;
      }

      categoryTotals[task.category] =
          (categoryTotals[task.category] ?? 0) + 1;
      priorityTotals[task.priority] =
          (priorityTotals[task.priority] ?? 0) + 1;
    }

    final List<ChartPoint> last7Days = <ChartPoint>[];
    for (int index = 6; index >= 0; index--) {
      final DateTime day = today.subtract(Duration(days: index));
      final int count = tasks.where((task) {
        return task.isCompleted &&
            task.completedAt != null &&
            AppDateUtils.isSameDay(task.completedAt, day);
      }).length;
      last7Days.add(
        ChartPoint(
          label: AppDateUtils.weekdayShort(day).substring(0, 1),
          value: count,
          date: day,
        ),
      );
    }

    final int weekStartOffset = weekStartsMonday ? 0 : 1;
    final int daysSinceWeekStart =
        (today.weekday - DateTime.monday + weekStartOffset + 7) % 7;
    final DateTime currentWeekStart = today.subtract(
      Duration(days: daysSinceWeekStart),
    );

    final List<ChartPoint> last4Weeks = <ChartPoint>[];
    for (int index = 3; index >= 0; index--) {
      final DateTime start = currentWeekStart.subtract(
        Duration(days: index * 7),
      );
      final DateTime end = start.add(const Duration(days: 7));
      final int count = tasks.where((task) {
        return task.isCompleted &&
            task.completedAt != null &&
            !task.completedAt!.isBefore(start) &&
            task.completedAt!.isBefore(end);
      }).length;
      last4Weeks.add(
        ChartPoint(
          label: AppDateUtils.shortDate(start),
          value: count,
          date: start,
        ),
      );
    }

    int streak = 0;
    DateTime cursor = completedDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    ChartPoint? bestDay;
    for (final ChartPoint point in last7Days) {
      if (point.value == 0) continue;
      if (bestDay == null || point.value > bestDay.value) {
        bestDay = point;
      }
    }

    final int completedThisWeek = tasks.where((task) {
      return task.isCompleted &&
          task.completedAt != null &&
          !task.completedAt!.isBefore(currentWeekStart);
    }).length;

    final int total = tasks.length;
    final double completionRate = total == 0 ? 0 : completed / total * 100;

    return ProductivityStats(
      totalTasks: total,
      completedTasks: completed,
      pendingTasks: total - completed,
      overdueTasks: overdue,
      dueTodayTasks: dueToday,
      completedToday: completedToday,
      upcomingTasks: upcoming,
      streakDays: streak,
      completionRate: completionRate,
      last7Days: last7Days,
      last4Weeks: last4Weeks,
      categoryTotals: categoryTotals,
      categoryCompleted: categoryCompleted,
      priorityTotals: priorityTotals,
      bestDayLabel: bestDay?.date != null
          ? AppDateUtils.weekdayLong(bestDay!.date!)
          : 'No data yet',
      bestDayCount: bestDay?.value ?? 0,
      completedThisWeek: completedThisWeek,
    );
  }

  static List<Task> todayFocus(List<Task> tasks) {
    final DateTime now = DateTime.now();
    final List<Task> todayTasks = tasks.where((task) {
      final bool dueToday =
          task.dueDate != null && AppDateUtils.isSameDay(task.dueDate, now);
      final bool completedToday = task.isCompletedToday;
      return dueToday || completedToday;
    }).toList();

    todayTasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return todayTasks;
  }
}
