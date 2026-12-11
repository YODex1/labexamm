enum TaskCategory {
  personal('personal', 'Personal'),
  work('work', 'Work'),
  school('school', 'School'),
  others('others', 'Others');

  const TaskCategory(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static TaskCategory fromStorage(String? value) {
    return TaskCategory.values.firstWhere(
      (category) => category.storageKey == value,
      orElse: () => TaskCategory.others,
    );
  }
}
