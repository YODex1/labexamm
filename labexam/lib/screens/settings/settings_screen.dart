import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../services/notification_service.dart';
import '../../state/settings_provider.dart';
import '../../state/task_provider.dart';
import '../../widgets/brand/app_logo.dart';
import '../../widgets/common/confirm_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _editName(SettingsProvider settings) async {
    final TextEditingController controller = TextEditingController(
      text: settings.displayName,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final AppPalette palette = dialogContext.palette;
        return AlertDialog(
          title: const Text('What should we call you?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Your name appears in the greeting on your dashboard.',
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 30,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'Your name',
                  counterText: '',
                ),
                onSubmitted: (value) =>
                    Navigator.of(dialogContext).pop(value),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (name == null || !mounted) return;
    await settings.setUserName(name);
    if (!mounted) return;
    showAppSnackBar(context, 'Greeting updated');
  }

  Future<void> _toggleNotifications(
    SettingsProvider settings,
    TaskProvider tasks,
    bool enabled,
  ) async {
    if (enabled && NotificationService.instance.isSupported) {
      final bool granted = await NotificationService.instance
          .requestPermissions();
      if (!mounted) return;
      if (!granted) {
        showAppSnackBar(
          context,
          'Notifications are blocked. Allow them in your device settings to get reminders.',
          isError: true,
          duration: const Duration(seconds: 4),
        );
        return;
      }
    }

    await settings.setNotificationsEnabled(enabled);
    await tasks.setNotificationsEnabled(enabled);
    if (!mounted) return;
    HapticFeedback.selectionClick();
    showAppSnackBar(
      context,
      enabled ? 'Reminders turned on' : 'Reminders paused',
    );
  }

  Future<void> _clearCompleted(TaskProvider tasks) async {
    if (tasks.completedCount == 0) return;
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Clear completed tasks?',
      message:
          '${tasks.completedCount} completed ${tasks.completedCount == 1 ? 'task' : 'tasks'} will be removed. Active tasks are untouched.',
      confirmLabel: 'Clear',
      icon: Icons.cleaning_services_outlined,
    );
    if (!confirmed || !mounted) return;
    final int count = await tasks.deleteCompleted();
    if (!mounted) return;
    showAppSnackBar(
      context,
      '$count completed ${count == 1 ? 'task' : 'tasks'} cleared',
    );
  }

  Future<void> _deleteAll(TaskProvider tasks) async {
    if (tasks.totalCount == 0) return;
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete all tasks?',
      message:
          'Every task, reminder, and completion record will be permanently deleted. This cannot be undone.',
      confirmLabel: 'Delete all',
      icon: Icons.delete_forever_rounded,
    );
    if (!confirmed || !mounted) return;
    final int count = await tasks.deleteAll();
    if (!mounted) return;
    showAppSnackBar(
      context,
      '$count ${count == 1 ? 'task' : 'tasks'} deleted',
    );
  }

  void _showPrivacy(BuildContext context) {
    final AppPalette palette = context.palette;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: <Widget>[
              Icon(Icons.shield_outlined, color: AppColors.primary, size: 22),
              SizedBox(width: 10),
              Expanded(child: Text('Private by design')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'TaskMate stores everything on your device in a private SQLite database. Nothing is uploaded, and no account is needed.',
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Reminders are scheduled locally through your device, so they work without an internet connection.',
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  void _showAbout(BuildContext context) {
    final AppPalette palette = context.palette;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AppLogo(size: 62),
                const SizedBox(height: 16),
                Text(
                  'TaskMate',
                  style: Theme.of(dialogContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Version ${AppConstants.version}',
                  style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'A calm, considered home for your tasks. Designed to help you focus on what matters, one small win at a time.',
                  textAlign: TextAlign.center,
                  style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settings = context.watch<SettingsProvider>();
    final TaskProvider tasks = context.watch<TaskProvider>();
    final AppPalette palette = context.palette;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 10, bottom: 150),
        children: <Widget>[
          _SettingsContent(child: _buildHeader(context)),
          _SettingsContent(
            top: 20,
            child: _buildProfileCard(context, settings),
          ),
          _SettingsContent(
            top: 24,
            child: _SectionLabel('Appearance'),
          ),
          _SettingsContent(
            top: 10,
            child: _buildAppearanceCard(context, settings),
          ),
          _SettingsContent(
            top: 24,
            child: _SectionLabel('Preferences'),
          ),
          _SettingsContent(
            top: 10,
            child: _buildPreferencesCard(context, settings, tasks),
          ),
          _SettingsContent(
            top: 24,
            child: _SectionLabel('Your data'),
          ),
          _SettingsContent(
            top: 10,
            child: _buildDataCard(context, tasks),
          ),
          _SettingsContent(
            top: 24,
            child: _SectionLabel('About'),
          ),
          _SettingsContent(
            top: 10,
            child: _buildAboutCard(context),
          ),
          _SettingsContent(
            top: 28,
            child: Column(
              children: <Widget>[
                AppWordmark(logoSize: 28, showTagline: false),
                const SizedBox(height: 8),
                Text(
                  '${AppConstants.tagline} · Version ${AppConstants.version}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.textSecondary,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppPalette palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Settings',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 28,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Make TaskMate feel like yours',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: palette.textSecondary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, SettingsProvider settings) {
    final String initial = settings.displayName.trim().isEmpty
        ? 'T'
        : settings.displayName.trim().substring(0, 1).toUpperCase();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => _editName(settings),
        child: Ink(
          decoration: BoxDecoration(
            gradient: AppColors.violetGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: -50,
                  right: -20,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              settings.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Local account · Private by design',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.68),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceCard(
    BuildContext context,
    SettingsProvider settings,
  ) {
    final AppPalette palette = context.palette;
    return _SurfaceCard(
      child: Row(
        children: ThemeMode.values.map((mode) {
          final bool selected = settings.themeMode == mode;
          final bool isLast = mode == ThemeMode.values.last;
          final IconData icon;
          final String label;
          switch (mode) {
            case ThemeMode.system:
              icon = Icons.brightness_auto_rounded;
              label = 'System';
            case ThemeMode.light:
              icon = Icons.light_mode_rounded;
              label = 'Light';
            case ThemeMode.dark:
              icon = Icons.dark_mode_rounded;
              label = 'Dark';
          }
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: isLast ? 0 : 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setThemeMode(mode);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: selected ? palette.primarySoft : palette.surfaceAlt,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? palette.primary : palette.border,
                        width: selected ? 1.4 : 1,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        Icon(
                          icon,
                          size: 21,
                          color: selected
                              ? palette.primary
                              : palette.textSecondary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: selected
                                    ? palette.primary
                                    : palette.textSecondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPreferencesCard(
    BuildContext context,
    SettingsProvider settings,
    TaskProvider tasks,
  ) {
    final AppPalette palette = context.palette;
    return _SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _SettingsRow(
            icon: Icons.notifications_active_outlined,
            iconColor: palette.primary,
            iconBackground: palette.primarySoft,
            title: 'Notifications',
            subtitle: settings.notificationsEnabled
                ? 'Gentle reminders for scheduled tasks'
                : 'Reminders are paused',
            trailing: Switch(
              value: settings.notificationsEnabled,
              onChanged: (value) =>
                  _toggleNotifications(settings, tasks, value),
            ),
          ),
          _RowDivider(palette: palette),
          _SettingsRow(
            icon: Icons.calendar_view_week_rounded,
            iconColor: palette.sky,
            iconBackground: palette.skySoft,
            title: 'Week starts on Monday',
            subtitle: settings.weekStartsMonday
                ? 'Calendar weeks run Monday to Sunday'
                : 'Calendar weeks run Sunday to Saturday',
            trailing: Switch(
              value: settings.weekStartsMonday,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                settings.setWeekStartsMonday(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard(BuildContext context, TaskProvider tasks) {
    final AppPalette palette = context.palette;
    return _SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _SettingsRow(
            icon: Icons.cleaning_services_outlined,
            iconColor: palette.mint,
            iconBackground: palette.mintSoft,
            title: 'Clear completed tasks',
            subtitle: tasks.completedCount == 0
                ? 'Nothing to clean up yet'
                : '${tasks.completedCount} completed ${tasks.completedCount == 1 ? 'task' : 'tasks'}',
            onTap: tasks.completedCount == 0
                ? null
                : () => _clearCompleted(tasks),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: tasks.completedCount == 0
                  ? palette.textSecondary.withValues(alpha: 0.35)
                  : palette.textSecondary,
            ),
          ),
          _RowDivider(palette: palette),
          _SettingsRow(
            icon: Icons.delete_forever_outlined,
            iconColor: palette.coral,
            iconBackground: palette.coralSoft,
            title: 'Delete all tasks',
            subtitle: tasks.totalCount == 0
                ? 'There are no tasks stored'
                : '${tasks.totalCount} ${tasks.totalCount == 1 ? 'task' : 'tasks'} stored on this device',
            titleColor: palette.coral,
            onTap: tasks.totalCount == 0 ? null : () => _deleteAll(tasks),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: tasks.totalCount == 0
                  ? palette.coral.withValues(alpha: 0.3)
                  : palette.coral,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    final AppPalette palette = context.palette;
    return _SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _SettingsRow(
            icon: Icons.info_outline_rounded,
            iconColor: palette.primary,
            iconBackground: palette.primarySoft,
            title: 'About TaskMate',
            subtitle: 'Version ${AppConstants.version}',
            onTap: () => _showAbout(context),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
          ),
          _RowDivider(palette: palette),
          _SettingsRow(
            icon: Icons.shield_outlined,
            iconColor: palette.mint,
            iconBackground: palette.mintSoft,
            title: 'Privacy',
            subtitle: 'Everything stays on your device',
            onTap: () => _showPrivacy(context),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
          ),
          _RowDivider(palette: palette),
          _SettingsRow(
            icon: Icons.code_rounded,
            iconColor: palette.amber,
            iconBackground: palette.amberSoft,
            title: 'Open-source licenses',
            subtitle: 'The packages that power TaskMate',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'TaskMate',
              applicationVersion: AppConstants.version,
              applicationLegalese: 'TaskMate · Made for focus.',
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.palette.textSecondary,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
        fontSize: 9.5,
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.titleColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        color: titleColor ?? palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontSize: 10.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 67,
      endIndent: 15,
      color: palette.border,
    );
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.child, this.top = 0});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 0),
          child: child,
        ),
      ),
    );
  }
}
