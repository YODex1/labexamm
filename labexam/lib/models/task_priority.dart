enum TaskPriority {
  low('low', 'Low', 0),
  medium('medium', 'Medium', 1),
  high('high', 'High', 2);

  const TaskPriority(this.storageKey, this.label, this.rank);

  final String storageKey;
  final String label;
  final int rank;

  static TaskPriority fromStorage(String? value) {
    return TaskPriority.values.firstWhere(
      (priority) => priority.storageKey == value,
      orElse: () => TaskPriority.medium,
    );
  }
}
