import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/auth_provider.dart';
import '../models/activity_item.dart';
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

          final currentMonthTotal = expenseProvider.currentMonthTotal;
          final currentMonthIncome = expenseProvider.currentMonthIncome;
          final budget = settingsProvider.monthlyBudget;
          final remaining = budget + currentMonthIncome - currentMonthTotal + loanProvider.totalBorrowed - loanProvider.totalLent;
          
          final currency = settingsProvider.currency;
          final currencySymbol = currency.contains('Rs.') ? 'Rs. ' : '\$ ';

          double progress = 0.0;
          if (budget > 0) {
            progress = (currentMonthTotal / budget).clamp(0.0, 1.0);
          }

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

                  // Hero Card (Remaining Budget)
                  _buildHeroCard(
                    context: context, 
                    remaining: remaining, 
                    budget: budget, 
                    spent: currentMonthTotal, 
                    progress: progress, 
                    currencySymbol: currencySymbol,
                    settingsProvider: settingsProvider,
                  ).animate().fade(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),

                  const SizedBox(height: 20),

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
                          title: 'Total Lent',
                          amount: loanProvider.totalLent,
                          subtitle: 'Owed to you',
                          color: AppColors.success,
                          currencySymbol: currencySymbol,
                          onTap: onNavigateToLent,
                        ),
                      ),
                    ],
                  ).animate().fade(duration: 500.ms, delay: 200.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 12),

                  Row(
                    children: [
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

  Widget _buildHeroCard({
    required BuildContext context,
    required double remaining,
    required double budget,
    required double spent,
    required double progress,
    required String currencySymbol,
    required SettingsProvider settingsProvider,
  }) {
    final bool isLow = remaining < 0 || progress > 0.9;
    
    // Gradient colors based on status
    final List<Color> gradientColors = isLow 
        ? [const Color(0xFFE53935), const Color(0xFFC62828)] // Red gradient
        : [const Color(0xFF3F51B5), const Color(0xFF1A237E)]; // Indigo/Purple gradient
        
    return GestureDetector(
      onTap: () {
        final TextEditingController controller = TextEditingController(text: remaining.toStringAsFixed(0));
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Edit Available Balance'),
              content: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Available Balance',
                  prefixText: currencySymbol,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final targetRemaining = double.tryParse(controller.text);
                    if (targetRemaining != null) {
                      final newBudget = targetRemaining - remaining + budget;
                      settingsProvider.setMonthlyBudget(newBudget);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
      child: Container(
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
              Icon(Icons.account_balance_wallet, color: Colors.white.withOpacity(0.8), size: 20),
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
              const SizedBox(width: 4),
              Icon(Icons.edit, color: Colors.white.withOpacity(0.6), size: 16),
            ],
          ),
          const SizedBox(height: 12),
          
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: remaining),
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
          
          const SizedBox(height: 28),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$currencySymbol${spent.toStringAsFixed(0)} spent',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.9)),
                );
              },
            ),
          ),
        ],
      ),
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

}
