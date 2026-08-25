import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../providers/settings_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer3<SettingsProvider, ExpenseProvider, AuthProvider>(
        builder: (context, settings, expenseProvider, authProvider, child) {
          if (settings.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authProvider.currentUser;

          return CustomScrollView(
            slivers: [
              // iOS-style Large Title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.largeTitle,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.37,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),

              // User Profile Section
              if (user != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppRadius.medium),
                              ),
                              child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.username,
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontWeight: FontWeight.w600,
                                      fontSize: AppTypography.body,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontSize: AppTypography.footnote,
                                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray3, size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Appearance Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, user != null ? 28 : 16, 20, 0),
                    child: _buildSectionHeader(context, 'Appearance'),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _buildSettingsRow(
                          context: context,
                          icon: Icons.dark_mode_rounded,
                          iconColor: AppColors.systemIndigo,
                          title: 'Dark Mode',
                          trailing: Switch.adaptive(
                            value: settings.isDarkMode,
                            onChanged: (bool value) {
                              settings.toggleDarkMode(value);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Notifications Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: _buildSectionHeader(context, 'Notifications'),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _buildSettingsRow(
                          context: context,
                          icon: Icons.notifications_rounded,
                          iconColor: AppColors.systemRed,
                          title: 'Daily Reminder',
                          trailing: Switch.adaptive(
                            value: settings.isDailyReminderEnabled,
                            onChanged: (bool value) {
                              settings.setDailyReminderEnabled(value);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ),
                        if (settings.isDailyReminderEnabled)
                          _buildSettingsRow(
                            context: context,
                            icon: Icons.access_time_rounded,
                            iconColor: AppColors.systemOrange,
                            title: 'Reminder Time',
                            subtitle: settings.reminderTime.format(context),
                            trailing: Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray3, size: 22),
                            onTap: () async {
                              final newTime = await showTimePicker(
                                context: context,
                                initialTime: settings.reminderTime,
                              );
                              if (newTime != null) {
                                settings.setReminderTime(newTime);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // Data Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: _buildSectionHeader(context, 'Data'),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _buildSettingsRow(
                          context: context,
                          icon: Icons.attach_money_rounded,
                          iconColor: AppColors.systemGreen,
                          title: 'Currency',
                          subtitle: settings.currency,
                          trailing: Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray3, size: 22),
                          onTap: () {
                            _showCurrencyPicker(context, settings);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Account Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: _buildSectionHeader(context, 'Account'),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _buildSettingsRow(
                          context: context,
                          icon: Icons.logout_rounded,
                          iconColor: AppColors.error,
                          title: 'Logout',
                          titleColor: AppColors.error,
                          onTap: () {
                            _showLogoutConfirmation(context, authProvider);
                          },
                        ),
                        _buildSettingsRow(
                          context: context,
                          icon: Icons.delete_forever_rounded,
                          iconColor: AppColors.error,
                          title: 'Clear All Data',
                          titleColor: AppColors.error,
                          subtitle: 'This cannot be undone',
                          onTap: () {
                            _showClearDataConfirmation(context, expenseProvider);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // About
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: _buildSectionHeader(context, 'About'),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) {
                        final version = snapshot.hasData ? snapshot.data!.version : '...';
                        final buildNumber = snapshot.hasData ? snapshot.data!.buildNumber : '';
                        final versionString = buildNumber.isNotEmpty ? 'v$version+$buildNumber' : 'v$version';

                        return _buildSettingsRow(
                          context: context,
                          icon: Icons.info_outline_rounded,
                          iconColor: AppColors.primary,
                          title: 'SpendWise',
                          subtitle: '$versionString · © Deneshkar DK',
                        );
                      },
                    ),
                  ),
                ),
              ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontFamily: AppTypography.fontFamily,
        fontSize: AppTypography.caption1,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSettingsRow({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    Color? titleColor,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.body,
                        fontWeight: FontWeight.w500,
                        color: titleColor ?? Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.footnote,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, SettingsProvider settings) {
    final currencies = ['LKR (Rs.)', 'USD (\$)', 'EUR (€)', 'GBP (£)'];

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Select Currency'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: currencies.map((c) {
              return RadioListTile<String>(
                title: Text(
                  c,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: AppTypography.body,
                  ),
                ),
                value: c,
                groupValue: settings.currency,
                activeColor: AppColors.primary,
                onChanged: (value) {
                  if (value != null) {
                    settings.setCurrency(value);
                    Navigator.of(ctx).pop();
                  }
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showClearDataConfirmation(BuildContext context, ExpenseProvider expenseProvider) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Clear All Data?'),
          content: const Text('Are you absolutely sure? This will delete all your expenses and cannot be reversed.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () {
                expenseProvider.clearAllExpenses();
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data has been cleared.')),
                );
              },
              child: const Text('Clear Data'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text('Are you sure you want to log out of your account?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () {
                Navigator.of(ctx).pop();
                authProvider.logout();
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }
}
