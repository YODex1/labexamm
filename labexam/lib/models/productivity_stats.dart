import 'task_category.dart';
import 'task_priority.dart';

class ChartPoint {
  const ChartPoint({
    required this.label,
    required this.value,
    this.date,
  });

  final String label;
  final int value;
  final DateTime? date;
}

class ProductivityStats {
  const ProductivityStats({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.dueTodayTasks,
    required this.completedToday,
    required this.upcomingTasks,
    required this.streakDays,
    required this.completionRate,
    required this.last7Days,
    required this.last4Weeks,
    required this.categoryTotals,
    required this.categoryCompleted,
    required this.priorityTotals,
    required this.bestDayLabel,
    required this.bestDayCount,
    required this.completedThisWeek,
  });

  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int dueTodayTasks;
  final int completedToday;
  final int upcomingTasks;
  final int streakDays;
  final double completionRate;
  final List<ChartPoint> last7Days;
  final List<ChartPoint> last4Weeks;
  final Map<TaskCategory, int> categoryTotals;
  final Map<TaskCategory, int> categoryCompleted;
  final Map<TaskPriority, int> priorityTotals;
  final String bestDayLabel;
  final int bestDayCount;
  final int completedThisWeek;

  bool get hasData => totalTasks > 0;

  int get completionPercent => completionRate.round();
}
