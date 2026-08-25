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
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 5,
                  margin: const EdgeInsets.only(top: 12, bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.systemGray4,
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8, left: 20, right: 20),
                child: Text(
                  'Download Report',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: AppTypography.title3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _buildSheetItem(
                context,
                icon: Icons.view_week_rounded,
                iconColor: AppColors.primary,
                title: 'By Week',
                onTap: () {
                  Navigator.pop(context);
                  _showWeekPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              _buildSheetItem(
                context,
                icon: Icons.calendar_month_rounded,
                iconColor: AppColors.systemGreen,
                title: 'By Month',
                onTap: () {
                  Navigator.pop(context);
                  _showMonthPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              _buildSheetItem(
                context,
                icon: Icons.calendar_today_rounded,
                iconColor: AppColors.systemOrange,
                title: 'By Year',
                onTap: () {
                  Navigator.pop(context);
                  _showYearPickerDialog(context, expenseProvider, loanProvider, settingsProvider);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSheetItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontWeight: FontWeight.w500,
                    fontSize: AppTypography.body,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.systemGray3, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  void _showWeekPickerDialog(BuildContext context, ExpenseProvider expenseProvider, LoanProvider loanProvider, SettingsProvider settingsProvider) {
    DateTime now = DateTime.now();
    DateTime currentStartOfWeek = now.subtract(Duration(days: now.weekday - 1));
    currentStartOfWeek = DateTime(currentStartOfWeek.year, currentStartOfWeek.month, currentStartOfWeek.day);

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
                TextButton(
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
          },
        );
      },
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
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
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
      },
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
                TextButton(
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
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Consumer3<ExpenseProvider, SettingsProvider, LoanProvider>(
          builder: (context, expenseProvider, settingsProvider, loanProvider, child) {
            if (expenseProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final categoryTotals = expenseProvider.getCategoryTotalsForCurrentMonth();
            final highestCategory = expenseProvider.highestSpendingCategory;
            final currentTotal = expenseProvider.currentMonthTotal;

            final currency = settingsProvider.currency;
            final currencySymbol = getCurrencySymbol(currency);
            final NumberFormat currencyFormat = NumberFormat.currency(
              symbol: currencySymbol,
              decimalDigits: 2,
            );

            return CustomScrollView(
              slivers: [
                // iOS-style Large Title
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: _ReportsTitle(),
                  ),
                ),

                // Export Button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: const Text('Export PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                          ),
                        ),
                        onPressed: () => _showDownloadOptions(context, expenseProvider, loanProvider, settingsProvider),
                      ),
                    ),
                  ),
                ),

                // Pie Chart Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Spending by Category',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.title3,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat.yMMMM().format(DateTime.now()),
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.footnote,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                          const SizedBox(height: 20),
                          CategoryPieChart(categoryTotals: categoryTotals, currencySymbol: currencySymbol),
                        ],
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Stats Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    child: Container(
                      decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                      ),
                      child: Column(
                        children: [
                          _buildStatRow(
                            context: context,
                            title: 'Total Spending',
                            value: currencyFormat.format(currentTotal),
                            icon: Icons.account_balance_wallet_rounded,
                            color: AppColors.primary,
                          ),
                          const Divider(height: 1, indent: 60),
                          _buildStatRow(
                            context: context,
                            title: 'Highest Category',
                            value: highestCategory,
                            icon: Icons.trending_up_rounded,
                            color: AppColors.error,
                          ),
                          const Divider(height: 1, indent: 60),
                          _buildStatRow(
                            context: context,
                            title: 'Number of Expenses',
                            value: '${expenseProvider.expenses.where((e) => !e.isIncome && e.date.year == DateTime.now().year && e.date.month == DateTime.now().month).length}',
                            icon: Icons.receipt_long_rounded,
                            color: AppColors.systemGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Breakdown Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                    child: Text(
                      'Breakdown',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.title3,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),

                if (categoryTotals.isEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'No expenses recorded this month.',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: AppTypography.subhead,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        String category = categoryTotals.keys.elementAt(index);
                        double amount = categoryTotals[category]!;

                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppCategories.getCategoryColor(category).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(AppRadius.small),
                                  ),
                                  child: Icon(
                                    AppCategories.getIconForCategory(category),
                                    color: AppCategories.getCategoryColor(category),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      fontWeight: FontWeight.w600,
                                      fontSize: AppTypography.subhead,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                Text(
                                  currencyFormat.format(amount),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontWeight: FontWeight.w600,
                                    fontSize: AppTypography.subhead,
                                    color: AppColors.error,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: categoryTotals.keys.length,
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
      ),
    );
  }

  Widget _buildStatRow({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontWeight: FontWeight.w500,
                fontSize: AppTypography.subhead,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontWeight: FontWeight.w600,
                fontSize: AppTypography.subhead,
                color: Theme.of(context).colorScheme.onSurface,
                letterSpacing: -0.3,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsTitle extends StatelessWidget {
  const _ReportsTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Reports',
      style: TextStyle(
        fontFamily: AppTypography.fontFamily,
        fontSize: AppTypography.largeTitle,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.37,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
