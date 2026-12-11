import 'package:flutter/foundation.dart';

import '../services/task_query_service.dart';

class AppNavigationProvider extends ChangeNotifier {
  int _tabIndex = 0;
  TaskFilter _taskFilter = TaskFilter.all;

  int get tabIndex => _tabIndex;
  TaskFilter get taskFilter => _taskFilter;

  void selectTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  void openTasks([TaskFilter filter = TaskFilter.all]) {
    _taskFilter = filter;
    _tabIndex = 1;
    notifyListeners();
  }

  void setTaskFilter(TaskFilter filter) {
    if (_taskFilter == filter) return;
    _taskFilter = filter;
    notifyListeners();
  }
}
