import 'package:flutter/foundation.dart';

import '../data/repositories/task_repository.dart';
import '../models/productivity_stats.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider(
    this._repository,
    this._notifications, {
    bool notificationsEnabled = true,
  }) : _notificationsEnabled = notificationsEnabled;

  final TaskRepository _repository;
  final NotificationService _notifications;

  List<Task> _tasks = const <Task>[];
  bool _isLoading = false;
  bool _notificationsEnabled;

  String? _errorMessage;

  List<Task> get tasks => List<Task>.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get notificationsEnabled => _notificationsEnabled;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((task) => task.isCompleted).length;
  int get overdueCount => _tasks.where((task) => task.isOverdue).length;
  int get pendingCount => totalCount - completedCount;

  double get completionRate {
    if (_tasks.isEmpty) return 0;
    return completedCount / _tasks.length;
  }

  Task? taskById(int id) {
    for (final Task task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  ProductivityStats stats({bool weekStartsMonday = true}) {
    return StatsService.build(
      _tasks,
      weekStartsMonday: weekStartsMonday,
    );
  }

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getAll();
      if (_notificationsEnabled) {
        await _rescheduleAll();
      }
    } catch (error) {
      _errorMessage = 'We could not load your tasks. Please try again.';
      debugPrint('TaskProvider.load failed: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  Future<void> addTask(Task task) async {
    final DateTime now = DateTime.now();
    final Task prepared = task.copyWith(
      createdAt: task.createdAt,
      updatedAt: now,
    );
    final Task inserted = await _repository.insert(prepared);
    _tasks = <Task>[..._tasks, inserted];
    notifyListeners();
    if (_notificationsEnabled) {
      await _notifications.scheduleTaskReminder(inserted);
    }
  }

  Future<void> updateTask(Task task) async {
    await _repository.update(task);
    final int index = _tasks.indexWhere((item) => item.id == task.id);
    if (index != -1) {
      final List<Task> next = <Task>[..._tasks];
      next[index] = task;
      _tasks = next;
      notifyListeners();
    }
    await _notifications.cancel(task.id ?? -1);
    if (_notificationsEnabled) {
      await _notifications.scheduleTaskReminder(task);
    }
  }

  Future<void> toggleCompleted(Task task) async {
    final int? id = task.id;
    if (id == null) return;
    final DateTime now = DateTime.now();
    final Task updated = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: task.isCompleted ? null : now,
      updatedAt: now,
    );
    await _repository.update(updated);
    final int index = _tasks.indexWhere((item) => item.id == id);
    if (index != -1) {
      final List<Task> next = <Task>[..._tasks];
      next[index] = updated;
      _tasks = next;
      notifyListeners();
    }
    if (updated.isCompleted) {
      await _notifications.cancel(id);
    } else if (_notificationsEnabled) {
      await _notifications.scheduleTaskReminder(updated);
    }
  }

  Future<void> deleteTask(Task task) async {
    final int? id = task.id;
    if (id == null) return;
    final int index = _tasks.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final List<Task> previous = _tasks;
    _tasks = <Task>[..._tasks]..removeAt(index);
    notifyListeners();

    try {
      await _repository.delete(id);
      await _notifications.cancel(id);
    } catch (error) {
      _tasks = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<int> deleteCompleted() async {
    final Set<int> completedIds = _tasks
        .where((task) => task.isCompleted && task.id != null)
        .map((task) => task.id!)
        .toSet();
    final int count = await _repository.deleteCompleted();
    _tasks = _tasks.where((task) => !task.isCompleted).toList(growable: false);
    notifyListeners();
    for (final int id in completedIds) {
      await _notifications.cancel(id);
    }
    return count;
  }

  Future<int> deleteAll() async {
    final int count = await _repository.deleteAll();
    _tasks = const <Task>[];
    notifyListeners();
    await _notifications.cancelAll();
    return count;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;
    _notificationsEnabled = enabled;
    if (enabled) {
      await _rescheduleAll();
    } else {
      await _notifications.cancelAll();
    }
    notifyListeners();
  }

  Future<void> _rescheduleAll() async {
    await _notifications.cancelAll();
    for (final Task task in _tasks) {
      if (task.isCompleted || task.reminderAt == null) continue;
      await _notifications.scheduleTaskReminder(task);
    }
  }

  Future<void> rescheduleReminders() async {
    if (!_notificationsEnabled) return;
    await _rescheduleAll();
  }
}
