import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/expense_chart.dart';
import '../utils/constants.dart';
import '../services/pdf_report_service.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  void _showDownloadOptions(BuildContext context, ExpenseProvider expenseProvider, SettingsProvider settingsProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Download Report',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.view_week),
                title: const Text('This Week'),
                onTap: () {
                  Navigator.pop(context);
                  final expenses = expenseProvider.getExpensesForCurrentWeek();
                  PdfReportService.generateAndPrintReport(expenses, 'This Week', settingsProvider.currency);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('This Month'),
                onTap: () {
                  Navigator.pop(context);
                  final expenses = expenseProvider.getExpensesForCurrentMonth();
                  PdfReportService.generateAndPrintReport(expenses, 'This Month', settingsProvider.currency);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('This Year'),
                onTap: () {
                  Navigator.pop(context);
                  final expenses = expenseProvider.getExpensesForCurrentYear();
                  PdfReportService.generateAndPrintReport(expenses, 'This Year', settingsProvider.currency);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          Consumer2<ExpenseProvider, SettingsProvider>(
            builder: (context, expenseProvider, settingsProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 8.0, bottom: 8.0),
                child: FilledButton.icon(
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Export PDF'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  onPressed: () => _showDownloadOptions(context, expenseProvider, settingsProvider),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<ExpenseProvider, SettingsProvider>(
        builder: (context, expenseProvider, settingsProvider, child) {
          if (expenseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final categoryTotals = expenseProvider.getCategoryTotalsForCurrentMonth();
          final highestCategory = expenseProvider.highestSpendingCategory;
          final currentTotal = expenseProvider.currentMonthTotal;
          
          final currency = settingsProvider.currency;
          final NumberFormat currencyFormat = NumberFormat.currency(
            symbol: currency.contains('Rs.') ? 'Rs. ' : '\$ ', 
            decimalDigits: 2
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  'Spending by Category',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  DateFormat.yMMMM().format(DateTime.now()),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Pie Chart
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CategoryPieChart(categoryTotals: categoryTotals),
                  ),
                ),
                const SizedBox(height: 24),

                // Statistics Summary
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blueGrey,
                            child: Icon(Icons.account_balance_wallet, color: Colors.white),
                          ),
                          title: const Text('Total Spending'),
                          trailing: Text(
                            currencyFormat.format(currentTotal),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.error,
                            child: Icon(Icons.trending_up, color: Colors.white),
                          ),
                          title: const Text('Highest Category'),
                          trailing: Text(
                            highestCategory,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Icon(Icons.receipt_long, color: Colors.white),
                          ),
                          title: const Text('Number of Expenses'),
                          trailing: Text(
                            '${expenseProvider.expenses.where((e) => e.date.year == DateTime.now().year && e.date.month == DateTime.now().month).length}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Detailed Breakdown List
                Text(
                  'Breakdown',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                if (categoryTotals.isEmpty)
                  const Center(child: Text('No expenses recorded this month.', style: TextStyle(color: Colors.grey)))
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categoryTotals.keys.length,
                    itemBuilder: (context, index) {
                      String category = categoryTotals.keys.elementAt(index);
                      double amount = categoryTotals[category]!;
                      
                      return Card(
                        elevation: 1,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(AppCategories.getIconForCategory(category), color: AppColors.primary),
                          title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
                          trailing: Text(
                            currencyFormat.format(amount),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
