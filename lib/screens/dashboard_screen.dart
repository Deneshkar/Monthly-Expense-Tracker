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
    return activities.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final username = authProvider.currentUser?.username ?? 'User';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Consumer3<ExpenseProvider, SettingsProvider, LoanProvider>(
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
            final currencySymbol = getCurrencySymbol(currency);
            final activities = _buildRecentActivity(expenseProvider, loanProvider);

            return RefreshIndicator(
              onRefresh: () async {
                await expenseProvider.loadAllExpenses();
                await loanProvider.loadAllLoans();
              },
              child: CustomScrollView(
                slivers: [
                  // iOS-style Large Title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${_getGreeting()}, $username',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: AppTypography.title1,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.37,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                const TextSpan(text: ' '),
                                TextSpan(
                                  text: '👋',
                                  style: TextStyle(
                                    fontSize: AppTypography.title1,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fade(duration: 400.ms).slideY(begin: 0.2, end: 0),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat.yMMMM().format(DateTime.now()),
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.body,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ).animate().fade(duration: 400.ms, delay: 100.ms),
                        ],
                      ),
                    ),
                  ),

                  // Balance Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: _buildBalanceCard(
                        context: context,
                        balance: availableBalance,
                        currencySymbol: currencySymbol,
                        onEdit: () => _showEditBalanceDialog(context, availableBalance, currencySymbol, settingsProvider),
                      ).animate().fade(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0),
                    ),
                  ),

                  // Quick Stats
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildQuickStat(
                              context: context,
                              title: 'Spent',
                              amount: currentMonthTotal,
                              color: AppColors.error,
                              currencySymbol: currencySymbol,
                              onTap: onNavigateToExpenses,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildQuickStat(
                              context: context,
                              title: 'Income',
                              amount: currentMonthIncome,
                              color: AppColors.success,
                              currencySymbol: currencySymbol,
                              onTap: onNavigateToIncomes,
                            ),
                          ),
                        ],
                      ).animate().fade(duration: 500.ms, delay: 200.ms),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildQuickStat(
                              context: context,
                              title: 'Lent',
                              amount: loanProvider.totalLent,
                              color: AppColors.primary,
                              currencySymbol: currencySymbol,
                              onTap: onNavigateToLent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildQuickStat(
                              context: context,
                              title: 'Borrowed',
                              amount: loanProvider.totalBorrowed,
                              color: AppColors.systemOrange,
                              currencySymbol: currencySymbol,
                              onTap: onNavigateToBorrowed,
                            ),
                          ),
                        ],
                      ).animate().fade(duration: 500.ms, delay: 300.ms),
                    ),
                  ),

                  // Section Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Activity',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.title3,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const AllActivitiesScreen()),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'See All',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: AppTypography.subhead,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fade(duration: 500.ms, delay: 400.ms),
                    ),
                  ),

                  // Activity List
                  if (activities.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48.0),
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_rounded, size: 56, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray4),
                              const SizedBox(height: 16),
                              Text(
                                'No recent activity',
                                style: TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: AppTypography.body,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fade(duration: 400.ms),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: ActivityCard(
                              item: activities[index],
                              currencySymbol: currencySymbol,
                            )
                                .animate()
                                .fade(duration: 400.ms, delay: (400 + (index * 50)).ms)
                                .slideX(begin: 0.1, end: 0),
                          );
                        },
                        childCount: activities.length,
                      ),
                    ),

                  // Bottom padding
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 100),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBalanceCard({
    required BuildContext context,
    required double balance,
    required String currencySymbol,
    required VoidCallback onEdit,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF007AFF), Color(0xFF0055D4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.extraLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: Colors.white.withOpacity(0.85), size: 20),
              const SizedBox(width: 8),
              Text(
                'Available Balance',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.subhead,
                  color: Colors.white.withOpacity(0.85),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: balance),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Text(
                      '$currencySymbol${value.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Icon(Icons.edit_rounded, color: Colors.white.withValues(alpha: 0.9), size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Money you currently have',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: AppTypography.footnote,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat({
    required BuildContext context,
    required String title,
    required double amount,
    required Color color,
    required String currencySymbol,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: AppTypography.footnote,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: amount),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Text(
                  '$currencySymbol${value.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: -0.5,
                  ),
                );
              },
            ),
          ],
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
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              Text(
                'This is your current available money.',
                style: TextStyle(
                  color: AppColors.secondaryLabel,
                  fontSize: AppTypography.footnote,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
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
