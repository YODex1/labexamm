import 'package:sqflite/sqflite.dart';

import '../../models/task.dart';
import '../local/app_database.dart';

class TaskRepository {
  TaskRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<Database> get _db => _appDatabase.database;

  Future<List<Task>> getAll() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'tasks',
      orderBy: 'is_completed ASC, due_at IS NULL ASC, due_at ASC, created_at DESC',
    );
    return rows.map(Task.fromMap).toList(growable: false);
  }

  Future<Task> insert(Task task) async {
    final Database db = await _db;
    final Map<String, Object?> values = task.toMap(includeId: false);
    final int id = await db.insert('tasks', values);
    return task.copyWith(id: id);
  }

  Future<void> update(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Cannot update a task without an id.');
    }
    final Database db = await _db;
    final int updated = await db.update(
      'tasks',
      task.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: <Object?>[task.id],
    );
    if (updated == 0) {
      throw StateError('Task ${task.id} no longer exists.');
    }
  }

  Future<void> delete(int id) async {
    final Database db = await _db;
    await db.delete('tasks', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<int> deleteCompleted() async {
    final Database db = await _db;
    return db.delete('tasks', where: 'is_completed = 1');
  }

  Future<int> deleteAll() async {
    final Database db = await _db;
    return db.delete('tasks');
  }
}
