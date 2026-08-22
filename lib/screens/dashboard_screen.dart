import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/auth_provider.dart';
import '../models/activity_item.dart';
import '../models/expense.dart';
import '../widgets/activity_card.dart';
import '../utils/constants.dart';
import 'add_expense_screen.dart';
import 'add_loan_screen.dart';
import 'all_activities_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToExpenses;
  final VoidCallback? onNavigateToIncomes;
  final VoidCallback? onNavigateToBorrowed;
  final VoidCallback? onNavigateToLent;

  const DashboardScreen({
    super.key, 
    this.onNavigateToExpenses,
    this.onNavigateToIncomes,
    this.onNavigateToBorrowed,
    this.onNavigateToLent,
  });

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

  List<ActivityItem> _buildRecentActivity(ExpenseProvider ep, LoanProvider lp) {
    final activities = ActivityItem.buildActivityList(ep, lp);
    // Return top 5
    return activities.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final username = authProvider.currentUser?.username ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Consumer3<ExpenseProvider, SettingsProvider, LoanProvider>(
        builder: (context, expenseProvider, settingsProvider, loanProvider, child) {
          if (expenseProvider.isLoading || settingsProvider.isLoading || loanProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final totalIncome = expenseProvider.totalLifetimeIncome;
          final totalExpense = expenseProvider.totalLifetimeExpenses;
          
          final currentMonthTotal = expenseProvider.currentMonthTotal;
          final currentMonthIncome = expenseProvider.currentMonthIncome;
          
          final availableBalance = settingsProvider.balanceOffset + totalIncome - totalExpense - loanProvider.totalLent + loanProvider.totalBorrowed;
          
          final currency = settingsProvider.currency;
          final currencySymbol = currency.contains('Rs.') ? 'Rs. ' : '\$ ';

          final activities = _buildRecentActivity(expenseProvider, loanProvider);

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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                    ],
                  ).animate().fade(duration: 400.ms).slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 24),

                  // Available Balance Card
                  _buildAvailableBalanceCard(
                    context: context,
                    balance: availableBalance,
                    currencySymbol: currencySymbol,
                    onEdit: () => _showEditBalanceDialog(context, availableBalance, currencySymbol, settingsProvider),
                  ).animate().fade(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
                  
                  const SizedBox(height: 24),

                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSmallStatCard(
                          title: 'Total Spent',
                          amount: currentMonthTotal,
                          subtitle: 'This month',
                          color: AppColors.error,
                          currencySymbol: currencySymbol,
                          onTap: onNavigateToExpenses,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSmallStatCard(
                          title: 'Total Income',
                          amount: currentMonthIncome,
                          subtitle: 'This month',
                          color: Colors.green,
                          currencySymbol: currencySymbol,
                          onTap: onNavigateToIncomes,
                        ),
                      ),
                    ],
                  ).animate().fade(duration: 500.ms, delay: 200.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildSmallStatCard(
                          title: 'Total Lent',
                          amount: loanProvider.totalLent,
                          subtitle: 'Owed to you',
                          color: AppColors.success,
                          currencySymbol: currencySymbol,
                          onTap: onNavigateToLent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSmallStatCard(
                          title: 'Total Borrowed',
                          amount: loanProvider.totalBorrowed,
                          subtitle: 'You need to repay',
                          color: Colors.orange,
                          currencySymbol: currencySymbol,
                          onTap: onNavigateToBorrowed,
                        ),
                      ),
                    ],
                  ).animate().fade(duration: 500.ms, delay: 300.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 32),

                  // Recent Activity Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Activity',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AllActivitiesScreen()),
                          );
                        },
                        child: const Text('See All'),
                      ),
                    ],
                  ).animate().fade(duration: 500.ms, delay: 400.ms),
                  const SizedBox(height: 12),
                  
                  // Activity List
                  if (activities.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48.0),
                        child: Column(
                          children: [
                            Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'No recent activity yet',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fade(duration: 400.ms)
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        return ActivityCard(
                          item: activities[index],
                          currencySymbol: currencySymbol,
                        )
                            .animate()
                            .fade(duration: 400.ms, delay: (400 + (index * 50)).ms)
                            .slideX(begin: 0.1, end: 0);
                      },
                    ),
                    
                  const SizedBox(height: 80), // Space for FAB
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvailableBalanceCard({
    required BuildContext context,
    required double balance,
    required String currencySymbol,
    required VoidCallback onEdit,
  }) {
    final List<Color> gradientColors = [const Color(0xFF3F51B5), const Color(0xFF1A237E)]; // Indigo/Purple gradient
        
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: gradientColors[1].withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.credit_card, color: Colors.white.withOpacity(0.8), size: 20),
              const SizedBox(width: 8),
              Text(
                'Available Balance',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: balance),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(Icons.edit, color: Colors.white.withOpacity(0.9), size: 24),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          Text(
            'Money you currently have',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStatCard({
    required String title,
    required double amount,
    required String subtitle,
    required Color color,
    required String currencySymbol,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {}, // Adds ripple effect
        borderRadius: BorderRadius.circular(20),
        splashColor: color.withOpacity(0.1),
        highlightColor: color.withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.15), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: color.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 12),
              
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: amount),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                      letterSpacing: -0.5,
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: color.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditBalanceDialog(BuildContext context, double currentBalance, String currencySymbol, SettingsProvider settingsProvider) {
    final controller = TextEditingController(text: currentBalance.toStringAsFixed(0));
    
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Available Balance'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('How much money do you currently have?'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Available Balance',
                  prefixText: currencySymbol,
                  border: const OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Text(
                'This is your current available money.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newBalance = double.tryParse(controller.text);
                if (newBalance != null) {
                  final difference = newBalance - currentBalance;
                  if (difference != 0) {
                    final newOffset = settingsProvider.balanceOffset + difference;
                    await settingsProvider.setBalanceOffset(newOffset);
                  }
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

}
