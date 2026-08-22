import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/loan_provider.dart';
import '../models/activity_item.dart';
import '../widgets/expense_chart.dart';
import '../utils/constants.dart';
import '../services/pdf_report_service.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  void _showDownloadOptions(BuildContext context, ExpenseProvider expenseProvider, LoanProvider loanProvider, SettingsProvider settingsProvider) {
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
                title: const Text('By Week'),
                onTap: () {
                  Navigator.pop(context);
                  _showWeekPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('By Month'),
                onTap: () {
                  Navigator.pop(context);
                  _showMonthPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('By Year'),
                onTap: () {
                  Navigator.pop(context);
                  _showYearPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showWeekPickerDialog(BuildContext context, ExpenseProvider expenseProvider, LoanProvider loanProvider, SettingsProvider settingsProvider) {
    DateTime now = DateTime.now();
    DateTime currentStartOfWeek = now.subtract(Duration(days: now.weekday - 1));
    currentStartOfWeek = DateTime(currentStartOfWeek.year, currentStartOfWeek.month, currentStartOfWeek.day);
    
    // Generate the past 52 weeks
    List<DateTime> pastWeeks = List.generate(52, (index) {
      return currentStartOfWeek.subtract(Duration(days: index * 7));
    });
    
    DateTime selectedWeek = pastWeeks.first;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Week'),
              content: DropdownButton<DateTime>(
                isExpanded: true,
                value: selectedWeek,
                items: pastWeeks.map((week) {
                  DateTime endOfWeek = week.add(const Duration(days: 6));
                  String label = '${DateFormat('MMM d').format(week)} - ${DateFormat('MMM d, yyyy').format(endOfWeek)}';
                  if (week == pastWeeks.first) {
                    label = 'This Week ($label)';
                  } else if (week == pastWeeks[1]) {
                    label = 'Last Week ($label)';
                  }
                  return DropdownMenuItem(
                    value: week,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => selectedWeek = val);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    
                    final startOfDay = selectedWeek;
                    final endOfWeek = startOfDay.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
                    
                    final allActivities = ActivityItem.buildActivityList(expenseProvider, loanProvider);
                    final activities = allActivities.where((a) => a.date.isAfter(startOfDay.subtract(const Duration(seconds: 1))) && a.date.isBefore(endOfWeek.add(const Duration(seconds: 1)))).toList();
                    
                    final label = 'Week of ${DateFormat.yMMMd().format(startOfDay)}';
                    final availableBalance = settingsProvider.balanceOffset + expenseProvider.totalLifetimeIncome - expenseProvider.totalLifetimeExpenses + loanProvider.totalBorrowed - loanProvider.totalLent;
                    PdfReportService.generateAndPrintReport(activities, label, settingsProvider.currency, availableBalance, loanProvider.totalLent, loanProvider.totalBorrowed);
                  },
                  child: const Text('Download'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  void _showMonthPickerDialog(BuildContext context, ExpenseProvider expenseProvider, LoanProvider loanProvider, SettingsProvider settingsProvider) {
    int selectedMonth = DateTime.now().month;
    int selectedYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Month'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      DropdownButton<int>(
                        value: selectedMonth,
                        items: List.generate(12, (index) {
                          return DropdownMenuItem(
                            value: index + 1,
                            child: Text(DateFormat('MMMM').format(DateTime(2000, index + 1))),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => selectedMonth = val);
                        },
                      ),
                      DropdownButton<int>(
                        value: selectedYear,
                        items: List.generate(10, (index) {
                          int year = DateTime.now().year - index;
                          return DropdownMenuItem(
                            value: year,
                            child: Text(year.toString()),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => selectedYear = val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    // Validation: check for future month
                    if (selectedYear == DateTime.now().year && selectedMonth > DateTime.now().month) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot select a future month')));
                      return;
                    }
                    
                    final allActivities = ActivityItem.buildActivityList(expenseProvider, loanProvider);
                    final activities = allActivities.where((a) => a.date.year == selectedYear && a.date.month == selectedMonth).toList();
                    final label = '${DateFormat('MMMM').format(DateTime(2000, selectedMonth))} $selectedYear';
                    final availableBalance = settingsProvider.balanceOffset + expenseProvider.totalLifetimeIncome - expenseProvider.totalLifetimeExpenses + loanProvider.totalBorrowed - loanProvider.totalLent;
                    PdfReportService.generateAndPrintReport(activities, label, settingsProvider.currency, availableBalance, loanProvider.totalLent, loanProvider.totalBorrowed);
                  },
                  child: const Text('Download'),
                ),
              ],
            );
          },
        );
      }
    );
  }

  void _showYearPickerDialog(BuildContext context, ExpenseProvider expenseProvider, LoanProvider loanProvider, SettingsProvider settingsProvider) {
    int selectedYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Year'),
              content: DropdownButton<int>(
                isExpanded: true,
                value: selectedYear,
                items: List.generate(10, (index) {
                  int year = DateTime.now().year - index;
                  return DropdownMenuItem(
                    value: year,
                    child: Text(year.toString()),
                  );
                }),
                onChanged: (val) {
                  if (val != null) setState(() => selectedYear = val);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    
                    final allActivities = ActivityItem.buildActivityList(expenseProvider, loanProvider);
                    final activities = allActivities.where((a) => a.date.year == selectedYear).toList();
                    final availableBalance = settingsProvider.balanceOffset + expenseProvider.totalLifetimeIncome - expenseProvider.totalLifetimeExpenses + loanProvider.totalBorrowed - loanProvider.totalLent;
                    PdfReportService.generateAndPrintReport(activities, 'Year $selectedYear', settingsProvider.currency, availableBalance, loanProvider.totalLent, loanProvider.totalBorrowed);
                  },
                  child: const Text('Download'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          Consumer3<ExpenseProvider, LoanProvider, SettingsProvider>(
            builder: (context, expenseProvider, loanProvider, settingsProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0, top: 8.0, bottom: 8.0),
                child: FilledButton.icon(
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Export PDF'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  onPressed: () => _showDownloadOptions(context, expenseProvider, loanProvider, settingsProvider),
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
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: CategoryPieChart(categoryTotals: categoryTotals),
                  ),
                ),
                const SizedBox(height: 24),

                // Statistics Summary
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      children: [
                        _buildStatRow(
                          title: 'Total Spending',
                          value: currencyFormat.format(currentTotal),
                          icon: Icons.account_balance_wallet,
                          color: Colors.blueGrey,
                        ),
                        _buildStatRow(
                          title: 'Highest Category',
                          value: highestCategory,
                          icon: Icons.trending_up,
                          color: AppColors.error,
                        ),
                        _buildStatRow(
                          title: 'Number of Expenses',
                          value: '${expenseProvider.expenses.where((e) => !e.isIncome && e.date.year == DateTime.now().year && e.date.month == DateTime.now().month).length}',
                          icon: Icons.receipt_long,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Detailed Breakdown List
                Text(
                  'Breakdown',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                if (categoryTotals.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No expenses recorded this month.', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categoryTotals.keys.length,
                    itemBuilder: (context, index) {
                      String category = categoryTotals.keys.elementAt(index);
                      double amount = categoryTotals[category]!;
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(AppCategories.getIconForCategory(category), color: AppColors.primary, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  category,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  currencyFormat.format(amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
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

  Widget _buildStatRow({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
