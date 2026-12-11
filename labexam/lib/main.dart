import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/navigation/app_keys.dart';
import 'core/navigation/app_router.dart';
import 'core/platform/database_factory_web_stub.dart'
    if (dart.library.js_interop) 'core/platform/database_factory_web.dart';
import 'data/local/app_database.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/task_repository.dart';
import 'services/notification_service.dart';
import 'state/app_navigation_provider.dart';
import 'state/settings_provider.dart';
import 'state/task_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  configureWebDatabaseFactory();

  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final SettingsProvider settingsProvider = SettingsProvider(
    SettingsRepository(preferences),
  );

  final NotificationService notifications = NotificationService.instance;
  await notifications.initialize();

  final TaskProvider taskProvider = TaskProvider(
    TaskRepository(AppDatabase.instance),
    notifications,
    notificationsEnabled: settingsProvider.notificationsEnabled,
  );
  await taskProvider.load();

  final AppNavigationProvider navigationProvider = AppNavigationProvider();

  notifications.onTaskSelected = (taskId) {
    final task = taskProvider.taskById(taskId);
    final BuildContext? context = AppKeys.navigatorKey.currentContext;
    if (task == null || context == null) return;
    AppRouter.openTaskForm(context, task: task);
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
        ),
        ChangeNotifierProvider<TaskProvider>.value(value: taskProvider),
        ChangeNotifierProvider<AppNavigationProvider>.value(
          value: navigationProvider,
        ),
      ],
      child: const TaskMateApp(),
    ),
  );
}
