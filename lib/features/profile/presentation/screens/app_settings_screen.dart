import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/spacing/app_spacing.dart';
import '../../../../core/widgets/action_rows/profile_action_row.dart';

class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  IconData _getThemeIcon(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  String _getThemeLabel(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  void _showThemeSelector(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.read(themeProvider);

    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.m,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    'Choose Theme',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.m),

              // Light Theme Option
              ProfileActionRow(
                icon: Icons.light_mode,
                label: 'Light',
                color: currentTheme == ThemeMode.light
                    ? Theme.of(context).colorScheme.primary
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).setTheme(ThemeMode.light);
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: AppSpacing.s),

              // Dark Theme Option
              ProfileActionRow(
                icon: Icons.dark_mode,
                label: 'Dark',
                color: currentTheme == ThemeMode.dark
                    ? Theme.of(context).colorScheme.primary
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).setTheme(ThemeMode.dark);
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: AppSpacing.s),

              // System Theme Option
              ProfileActionRow(
                icon: Icons.brightness_auto,
                label: 'System',
                color: currentTheme == ThemeMode.system
                    ? Theme.of(context).colorScheme.primary
                    : null,
                onTap: () {
                  ref.read(themeProvider.notifier).setTheme(ThemeMode.system);
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: AppSpacing.l),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Appearance section
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: AppSpacing.xs),

              // Theme Setting
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.s),
                ),
                child: ProfileActionRow(
                  icon: _getThemeIcon(currentTheme),
                  label: 'Theme - ${_getThemeLabel(currentTheme)}',
                  onTap: () => _showThemeSelector(context, ref),
                ),
              ),

              // const SizedBox(height: AppSpacing.xl),

              // Future sections can be added here
              // For example:
              // Text(
              //   'Notifications',
              //   style: Theme.of(context).textTheme.bodyMedium,
              // ),
              //
              // const SizedBox(height: AppSpacing.xs),
              //
              // ProfileActionRow(
              //   icon: Icons.notifications_outlined,
              //   label: 'Push notifications',
              //   onTap: () {
              //     // TODO: Implement notification settings
              //   },
              // ),
              //
              // const SizedBox(height: AppSpacing.s),
              //
              // ProfileActionRow(
              //   icon: Icons.volume_up_outlined,
              //   label: 'Sound & vibration',
              //   onTap: () {
              //     // TODO: Implement sound settings
              //   },
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
