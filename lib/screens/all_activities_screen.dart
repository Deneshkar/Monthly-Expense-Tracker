import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/loan_provider.dart';
import '../models/activity_item.dart';
import '../widgets/activity_card.dart';
import '../providers/settings_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AllActivitiesScreen extends StatelessWidget {
  const AllActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Activity'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Consumer3<ExpenseProvider, LoanProvider, SettingsProvider>(
        builder: (context, expenseProvider, loanProvider, settingsProvider, child) {
          final currency = settingsProvider.currency;
          final currencySymbol = currency.contains('Rs.') ? 'Rs. ' : '\$ ';

          final activities = ActivityItem.buildActivityList(expenseProvider, loanProvider);

          if (activities.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'No activity found',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ).animate().fade(duration: 400.ms);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              return ActivityCard(
                item: activities[index],
                currencySymbol: currencySymbol,
              ).animate()
                .fade(duration: 400.ms, delay: (index * 50).ms)
                .slideX(begin: 0.1, end: 0);
            },
          );
        },
      ),
    );
  }
}
