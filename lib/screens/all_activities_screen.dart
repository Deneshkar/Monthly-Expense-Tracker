import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/loan_provider.dart';
import '../models/activity_item.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AllActivitiesScreen extends StatelessWidget {
  const AllActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('All Activity'),
      ),
      body: Consumer3<ExpenseProvider, LoanProvider, SettingsProvider>(
        builder: (context, expenseProvider, loanProvider, settingsProvider, child) {
          final currencySymbol = getCurrencySymbol(settingsProvider.currency);
          final activities = ActivityItem.buildActivityList(expenseProvider, loanProvider);

          if (activities.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_rounded,
              title: 'No activity yet',
              subtitle: 'Your transactions will appear here',
            ).animate().fade(duration: 400.ms);
          }

          return RefreshIndicator(
            onRefresh: () async {
              await expenseProvider.loadAllExpenses();
              await loanProvider.loadAllLoans();
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ActivityCard(
                    item: activities[index],
                    currencySymbol: currencySymbol,
                  )
                      .animate()
                      .fade(duration: 400.ms, delay: (index * 50).ms)
                      .slideX(begin: 0.1, end: 0),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
