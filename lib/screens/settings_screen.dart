import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/expense_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer2<SettingsProvider, ExpenseProvider>(
        builder: (context, settings, expenseProvider, child) {
          if (settings.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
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
              
              // About
              const ListTile(
                leading: Icon(Icons.info),
                title: Text('About'),
                subtitle: Text('Simple Expense Tracker v1.0.0'),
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
}
