import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/expense_card.dart';
import '../widgets/empty_state.dart';
import '../utils/constants.dart';
import 'add_income_screen.dart';

class IncomesScreen extends StatelessWidget {
  const IncomesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Incomes',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.largeTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.37,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Expanded(
              child: Consumer2<ExpenseProvider, SettingsProvider>(
                builder: (context, provider, settingsProvider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final incomes = provider.expenses.where((e) => e.isIncome).toList();

                  if (incomes.isEmpty) {
                    return const EmptyState(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'No incomes yet',
                      subtitle: 'Tap the + button to add your first income',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await provider.loadAllExpenses();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 100),
                      itemCount: incomes.length,
                      itemBuilder: (context, index) {
                        final income = incomes[index];
                        return ExpenseCard(
                          expense: income,
                          currencySymbol: getCurrencySymbol(settingsProvider.currency),
                          onDelete: () {
                            provider.deleteExpense(income.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Income deleted')),
                            );
                          },
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddIncomeScreen(income: income),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
