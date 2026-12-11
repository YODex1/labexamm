import '../core/utils/date_utils.dart';
import 'task_category.dart';
import 'task_priority.dart';

class Task {
  const Task({
    this.id,
    required this.title,
    this.description = '',
    this.category = TaskCategory.others,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.reminderAt,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  static const Object _unset = Object();

  final int? id;
  final String title;
  final String description;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime? reminderAt;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasDueDate => dueDate != null;

  bool get hasReminder => reminderAt != null;

  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  bool get isDueToday =>
      dueDate != null && AppDateUtils.isSameDay(dueDate, DateTime.now());

  bool get isUpcoming {
    if (isCompleted || dueDate == null) return false;
    return AppDateUtils.dateOnly(dueDate!).isAfter(AppDateUtils.today());
  }

  bool get isCompletedToday =>
      isCompleted &&
      completedAt != null &&
      AppDateUtils.isSameDay(completedAt, DateTime.now());

  bool isDueOn(DateTime day) =>
      dueDate != null && AppDateUtils.isSameDay(dueDate, day);

  bool wasCompletedOn(DateTime day) =>
      isCompleted &&
      completedAt != null &&
      AppDateUtils.isSameDay(completedAt, day);

  Task copyWith({
    Object? id = _unset,
    String? title,
    String? description,
    TaskCategory? category,
    TaskPriority? priority,
    Object? dueDate = _unset,
    Object? reminderAt = _unset,
    bool? isCompleted,
    Object? completedAt = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: identical(id, _unset) ? this.id : id as int?,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: identical(dueDate, _unset) ? this.dueDate : dueDate as DateTime?,
      reminderAt: identical(reminderAt, _unset)
          ? this.reminderAt
          : reminderAt as DateTime?,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: identical(completedAt, _unset)
          ? this.completedAt
          : completedAt as DateTime?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Task.fromMap(Map<String, Object?> map) {
    return Task(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: TaskCategory.fromStorage(map['category'] as String?),
      priority: TaskPriority.fromStorage(map['priority'] as String?),
      dueDate: _dateFromMap(map['due_at']),
      reminderAt: _dateFromMap(map['reminder_at']),
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      completedAt: _dateFromMap(map['completed_at']),
      createdAt:
          _dateFromMap(map['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          _dateFromMap(map['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, Object?> toMap({bool includeId = true}) {
    return <String, Object?>{
      if (includeId && id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category.storageKey,
      'priority': priority.storageKey,
      'due_at': dueDate?.millisecondsSinceEpoch,
      'reminder_at': reminderAt?.millisecondsSinceEpoch,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  static DateTime? _dateFromMap(Object? value) {
    if (value == null) return null;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }

  @override
  String toString() => 'Task(id: $id, title: $title, done: $isCompleted)';
}
