import 'package:flutter_test/flutter_test.dart';
import 'package:labexam/core/utils/date_utils.dart';
import 'package:labexam/models/task.dart';
import 'package:labexam/models/task_category.dart';
import 'package:labexam/models/task_priority.dart';

void main() {
  group('Task model', () {
    test('round-trips through a database map', () {
      final DateTime now = DateTime(2026, 12, 11, 9, 30);
      final Task task = Task(
        id: 7,
        title: 'Finish the report',
        description: 'Quarterly summary',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: now.add(const Duration(days: 1)),
        createdAt: now,
        updatedAt: now,
      );

      final Task restored = Task.fromMap(task.toMap());

      expect(restored.id, 7);
      expect(restored.title, 'Finish the report');
      expect(restored.category, TaskCategory.work);
      expect(restored.priority, TaskPriority.high);
      expect(restored.dueDate, task.dueDate);
      expect(restored.isCompleted, isFalse);
    });

    test('copyWith can clear an optional date', () {
      final Task task = Task(
        title: 'Call dentist',
        dueDate: DateTime(2026, 12, 12),
        createdAt: DateTime(2026, 12, 11),
        updatedAt: DateTime(2026, 12, 11),
      );

      expect(task.copyWith(dueDate: null).dueDate, isNull);
      expect(task.copyWith(isCompleted: true).isCompleted, isTrue);
    });
  });

  group('AppDateUtils', () {
    test('aligns month grids to the configured first weekday', () {
      final DateTime december = DateTime(2026, 12, 1);
      final DateTime mondayStart = AppDateUtils.gridStart(
        december,
        weekStartsMonday: true,
      );
      final DateTime sundayStart = AppDateUtils.gridStart(
        december,
        weekStartsMonday: false,
      );

      expect(mondayStart.weekday, DateTime.monday);
      expect(sundayStart.weekday, DateTime.sunday);
      expect(mondayStart.isAfter(december), isFalse);
    });

    test('produces friendly due labels', () {
      final DateTime reference = DateTime(2026, 12, 11, 10);
      expect(
        AppDateUtils.dueLabel(reference, reference: reference),
        'Today',
      );
      expect(
        AppDateUtils.dueLabel(
          reference.add(const Duration(days: 1)),
          reference: reference,
        ),
        'Tomorrow',
      );
    });
  });
}
