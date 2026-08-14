import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/expense_card.dart';
import '../utils/constants.dart';
import 'add_expense_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToExpenses;

  const DashboardScreen({super.key, this.onNavigateToExpenses});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final username = authProvider.currentUser?.username ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: Consumer3<ExpenseProvider, SettingsProvider, LoanProvider>(
        builder: (context, expenseProvider, settingsProvider, loanProvider, child) {
          if (expenseProvider.isLoading || settingsProvider.isLoading || loanProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final currentMonthTotal = expenseProvider.currentMonthTotal;
          final budget = settingsProvider.monthlyBudget;
          // Remaining = Budget - Spent + Borrowed - Lent
          // Borrowing increases remaining (extra cash in hand).
          // Lending decreases remaining (cash temporarily given away).
          // Repaying/receiving back auto-adjusts via paidAmount on loan records.
          final remaining = budget - currentMonthTotal + loanProvider.totalBorrowed - loanProvider.totalLent;
          
          final currency = settingsProvider.currency;
          final NumberFormat currencyFormat = NumberFormat.currency(
            symbol: currency.contains('Rs.') ? 'Rs. ' : '\$ ', 
            decimalDigits: 2
          );

          // Calculate budget percentage
          double progress = 0.0;
          if (budget > 0) {
            progress = (currentMonthTotal / budget).clamp(0.0, 1.0);
          }

          return RefreshIndicator(
            onRefresh: () async {
              await expenseProvider.loadAllExpenses();
              await loanProvider.loadAllLoans();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting & Month
                  Text(
                    '${_getGreeting()}, $username 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat.yMMMM().format(DateTime.now()),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary Cards Grid
                  LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                      
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 1.5,
                        children: [
                          SummaryCard(
                            title: 'Total Spent',
                            amount: currencyFormat.format(currentMonthTotal),
                            icon: Icons.account_balance_wallet,
                            color: AppColors.primary,
                          ),
                          SummaryCard(
                            title: 'Budget',
                            amount: currencyFormat.format(budget),
                            icon: Icons.flag,
                            color: Colors.blueGrey,
                          ),
                          SummaryCard(
                            title: 'Remaining',
                            amount: currencyFormat.format(remaining),
                            icon: remaining >= 0 ? Icons.check_circle : Icons.warning,
                            color: remaining >= 0 ? AppColors.success : AppColors.error,
                          ),
                          SummaryCard(
                            title: 'Total Borrowed',
                            amount: currencyFormat.format(loanProvider.totalBorrowed),
                            icon: Icons.arrow_downward,
                            color: AppColors.error,
                          ),
                          SummaryCard(
                            title: 'Total Lent',
                            amount: currencyFormat.format(loanProvider.totalLent),
                            icon: Icons.arrow_upward,
                            color: AppColors.success,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Budget Progress
                  Text(
                    'Budget Usage',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(6),
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      progress > 0.9 ? AppColors.error : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toStringAsFixed(1)}% of your monthly budget used.',
                    style: TextStyle(
                      color: progress > 0.9 ? AppColors.error : Colors.grey.shade700,
                      fontWeight: progress > 0.9 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Recent Expenses Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Expenses',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (onNavigateToExpenses != null)
                        TextButton(
                          onPressed: onNavigateToExpenses,
                          child: const Text('See All in Tab'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Recent Expenses List
                  if (expenseProvider.recentExpenses.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          'No recent expenses.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: expenseProvider.recentExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = expenseProvider.recentExpenses[index];
                        return ExpenseCard(
                          expense: expense,
                          onDelete: () {
                            expenseProvider.deleteExpense(expense.id!);
                          },
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddExpenseScreen(expense: expense),
                              ),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
