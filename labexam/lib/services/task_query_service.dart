import '../core/utils/date_utils.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import '../models/task_priority.dart';

enum TaskFilter {
  all('All'),
  today('Today'),
  upcoming('Upcoming'),
  completed('Completed'),
  overdue('Overdue');

  const TaskFilter(this.label);

  final String label;
}

enum TaskSort {
  dueDate('Due date'),
  priority('Priority'),
  created('Recently added'),
  title('Title');

  const TaskSort(this.label);

  final String label;
}

abstract final class TaskQueryService {
  static List<Task> apply({
    required List<Task> tasks,
    TaskFilter filter = TaskFilter.all,
    TaskCategory? category,
    String query = '',
    TaskSort sort = TaskSort.dueDate,
    bool ascending = true,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();
    final DateTime now = DateTime.now();
    final DateTime today = AppDateUtils.dateOnly(now);

    final List<Task> filtered = tasks.where((task) {
      if (category != null && task.category != category) return false;

      if (normalizedQuery.isNotEmpty) {
        final bool matchesTitle = task.title.toLowerCase().contains(
          normalizedQuery,
        );
        final bool matchesDescription = task.description.toLowerCase().contains(
          normalizedQuery,
        );
        final bool matchesCategory = task.category.label.toLowerCase().contains(
          normalizedQuery,
        );
        if (!matchesTitle && !matchesDescription && !matchesCategory) {
          return false;
        }
      }

      switch (filter) {
        case TaskFilter.all:
          return true;
        case TaskFilter.today:
          return task.dueDate != null &&
              AppDateUtils.isSameDay(task.dueDate, now);
        case TaskFilter.upcoming:
          return !task.isCompleted &&
              task.dueDate != null &&
              AppDateUtils.dateOnly(task.dueDate!).isAfter(today);
        case TaskFilter.completed:
          return task.isCompleted;
        case TaskFilter.overdue:
          return task.isOverdue;
      }
    }).toList();

    filtered.sort((a, b) => _compare(a, b, sort, ascending));
    return filtered;
  }

  static int _compare(Task a, Task b, TaskSort sort, bool ascending) {
    // Completed tasks always settle after active ones for date/priority sorts.
    if (sort != TaskSort.title && a.isCompleted != b.isCompleted) {
      return a.isCompleted ? 1 : -1;
    }

    int result;
    switch (sort) {
      case TaskSort.dueDate:
        if (a.dueDate == null && b.dueDate == null) {
          result = b.createdAt.compareTo(a.createdAt);
        } else if (a.dueDate == null) {
          result = 1;
        } else if (b.dueDate == null) {
          result = -1;
        } else {
          result = a.dueDate!.compareTo(b.dueDate!);
        }
        break;
      case TaskSort.priority:
        result = b.priority.rank.compareTo(a.priority.rank);
        break;
      case TaskSort.created:
        result = b.createdAt.compareTo(a.createdAt);
        break;
      case TaskSort.title:
        result = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        break;
    }

    if (!ascending) result = -result;
    if (result == 0) {
      result = (a.id ?? 0).compareTo(b.id ?? 0);
    }
    return result;
  }

  static int priorityRank(TaskPriority priority) => priority.rank;
}
