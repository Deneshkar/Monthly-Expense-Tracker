import 'package:flutter/material.dart';
import '../providers/expense_provider.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

enum ActivityType {
  expense,
  income,
  lent,
  borrowed,
  repayment,
}

class ActivityItem {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final ActivityType type;
  final String subtitle;
  final IconData icon;

  const ActivityItem({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.subtitle,
    required this.icon,
  });

  static List<ActivityItem> buildActivityList(ExpenseProvider ep, LoanProvider lp) {
    List<ActivityItem> activities = [];

    // Add Expenses & Incomes
    for (var expense in ep.expenses) {
      if (expense.isIncome) {
        activities.add(ActivityItem(
          id: expense.id,
          title: expense.category.isEmpty ? 'Income' : expense.category,
          amount: expense.amount,
          date: expense.date,
          type: ActivityType.income,
          subtitle: 'Income',
          icon: Icons.account_balance_wallet_rounded,
        ));
      } else {
        activities.add(ActivityItem(
          id: expense.id,
          title: expense.category,
          amount: expense.amount,
          date: expense.date,
          type: ActivityType.expense,
          subtitle: 'Expense',
          icon: AppCategories.getIconForCategory(expense.category),
        ));
      }
    }

    // Add Loans
    for (var loan in lp.loans) {
      activities.add(ActivityItem(
        id: loan.id,
        title: loan.type == 'lent' ? 'Lent to ${loan.name}' : 'Borrowed from ${loan.name}',
        amount: loan.amount,
        date: loan.date,
        type: loan.type == 'lent' ? ActivityType.lent : ActivityType.borrowed,
        subtitle: loan.type == 'lent' ? 'Lent Money' : 'Borrowed Money',
        icon: loan.type == 'lent' ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
      ));
    }

    // Add Repayments
    for (var rep in lp.allRepayments) {
      // Find the loan name
      final loan = lp.loans.firstWhere((l) => l.id == rep.loanId, orElse: () => lp.loans.first);
      final isLent = loan.type == 'lent';
      
      activities.add(ActivityItem(
        id: rep.id,
        title: isLent ? 'Repaid by ${loan.name}' : 'Repaid to ${loan.name}',
        amount: rep.amount,
        date: rep.date,
        type: ActivityType.repayment,
        subtitle: 'Repayment',
        icon: isLent ? Icons.south_west_rounded : Icons.north_east_rounded,
      ));
    }

    // Sort by date descending
    activities.sort((a, b) => b.date.compareTo(a.date));

    return activities;
  }
}
