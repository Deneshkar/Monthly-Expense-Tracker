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
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer3<SettingsProvider, ExpenseProvider, AuthProvider>(
        builder: (context, settings, expenseProvider, authProvider, child) {
          if (settings.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authProvider.currentUser;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // User Profile Section
              if (user != null) ...[
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const EditProfileScreen(),
                        ),
                      );
                    },
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: const Icon(Icons.person, color: AppColors.primary),
                      ),
                      title: Text(
                        user.username,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      subtitle: Text(user.email),
                      trailing: const Icon(Icons.edit, size: 20, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Theme settings
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Toggle between light and dark themes'),
                secondary: const Icon(Icons.dark_mode),
                value: settings.isDarkMode,
                onChanged: (bool value) {
                  settings.toggleDarkMode(value);
                  // NOTE: In a complete app, we'd apply this theme change at the MaterialApp level.
                  // Since we are using system theme currently in main.dart, we'll update it later.
                },
              ),
              const Divider(),
              
              // Daily Reminder Settings
              SwitchListTile(
                title: const Text('Daily Reminder'),
                subtitle: const Text('Get notified to log your expenses'),
                secondary: const Icon(Icons.notifications_active),
                value: settings.isDailyReminderEnabled,
                onChanged: (bool value) {
                  settings.setDailyReminderEnabled(value);
                },
              ),
              if (settings.isDailyReminderEnabled)
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Reminder Time'),
                  subtitle: Text('Current: ${settings.reminderTime.format(context)}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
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
              const Divider(),
              
              // Currency Settings
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Currency'),
                subtitle: Text('Current: ${settings.currency}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showCurrencyPicker(context, settings);
                },
              ),
              const Divider(),
              
              // Budget Settings
              ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: const Text('Monthly Budget'),
                subtitle: Text('Current: ${settings.currency} ${settings.monthlyBudget.toStringAsFixed(0)}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showBudgetEditor(context, settings);
                },
              ),
              const Divider(),
              
              // Clear Data
              ListTile(
                leading: const Icon(Icons.delete_forever, color: AppColors.error),
                title: const Text('Clear All Data', style: TextStyle(color: AppColors.error)),
                subtitle: const Text('Warning: This cannot be undone!'),
                onTap: () {
                  _showClearDataConfirmation(context, expenseProvider);
                },
              ),
              const Divider(),
              
              // Logout
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: const Text('Logout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                subtitle: const Text('Log out of your account'),
                onTap: () {
                  _showLogoutConfirmation(context, authProvider);
                },
              ),
              const Divider(),

              // About
              FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) {
                  final version = snapshot.hasData ? snapshot.data!.version : 'Loading...';
                  final buildNumber = snapshot.hasData ? snapshot.data!.buildNumber : '';
                  final versionString = buildNumber.isNotEmpty ? 'v$version+$buildNumber' : 'v$version';
                  
                  return ListTile(
                    leading: const Icon(Icons.info, color: AppColors.primary),
                    title: const Text('SpendWise', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$versionString\n© Deneshkar DK'),
                    isThreeLine: true,
                  );
                },
              ),
            ],
          );
        },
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
                title: Text(c),
                value: c,
                groupValue: settings.currency,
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

  void _showBudgetEditor(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(text: settings.monthlyBudget.toString());
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Monthly Budget'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Budget Amount',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newBudget = double.tryParse(controller.text);
                if (newBudget != null && newBudget >= 0) {
                  settings.setMonthlyBudget(newBudget);
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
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
