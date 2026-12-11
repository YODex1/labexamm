import 'package:flutter/material.dart';

import '../../core/navigation/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'pressable_scale.dart';

class TaskMateFab extends StatelessWidget {
  const TaskMateFab({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'New task',
      child: PressableScale(
        onTap: () => AppRouter.openTaskForm(context),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: AppColors.violetGradient,
            borderRadius: BorderRadius.circular(21),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 29,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
