import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../screens/tasks/task_form_screen.dart';
import '../../widgets/common/confirm_dialog.dart';
import 'app_keys.dart';
import 'task_form_outcome.dart';

abstract final class AppRouter {
  static Future<TaskFormOutcome?> openTaskForm(
    BuildContext context, {
    Task? task,
    DateTime? initialDate,
  }) async {
    final TaskFormOutcome? outcome = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<TaskFormOutcome>(
      PageRouteBuilder<TaskFormOutcome>(
        settings: const RouteSettings(name: '/task-form'),
        fullscreenDialog: true,
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) {
          return TaskFormScreen(task: task, initialDate: initialDate);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final CurvedAnimation curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

    if (outcome == null) return null;

    final BuildContext? messengerContext = AppKeys.navigatorKey.currentContext;
    if (messengerContext != null && messengerContext.mounted) {
      final String message;
      switch (outcome) {
        case TaskFormOutcome.created:
          message = 'Task added to your day';
          break;
        case TaskFormOutcome.updated:
          message = 'Task updated';
          break;
        case TaskFormOutcome.deleted:
          message = 'Task deleted';
          break;
      }
      showAppSnackBar(messengerContext, message);
    }
    return outcome;
  }
}
