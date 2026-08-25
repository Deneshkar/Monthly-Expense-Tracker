import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/expense_card.dart';
import '../widgets/empty_state.dart';
import '../utils/constants.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _selectedCategoryFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // iOS-style Large Title
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Expenses',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.largeTitle,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.37,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),

            // Category Filter Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: ['All', ...AppCategories.all].length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = ['All', ...AppCategories.all][index];
                  final isSelected = _selectedCategoryFilter == category;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategoryFilter = category;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).dividerTheme.color ?? AppColors.systemGray5,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.subhead,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Expense List
            Expanded(
              child: Consumer2<ExpenseProvider, SettingsProvider>(
                builder: (context, provider, settingsProvider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final baseExpenses = provider.expenses.where((e) => !e.isIncome).toList();
                  final filteredExpenses = _selectedCategoryFilter == 'All'
                      ? baseExpenses
                      : baseExpenses.where((e) => e.category == _selectedCategoryFilter).toList();

                  if (filteredExpenses.isEmpty) {
                    return EmptyState(
                      icon: Icons.receipt_long_rounded,
                      title: _selectedCategoryFilter == 'All'
                          ? 'No expenses yet'
                          : 'No expenses found for $_selectedCategoryFilter',
                      subtitle: _selectedCategoryFilter == 'All'
                          ? 'Tap the + button to add your first expense'
                          : null,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await provider.loadAllExpenses();
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 100),
                      itemCount: filteredExpenses.length,
                      itemBuilder: (context, index) {
                        final expense = filteredExpenses[index];
                        return ExpenseCard(
                          expense: expense,
                          currencySymbol: getCurrencySymbol(settingsProvider.currency),
                          onDelete: () {
                            provider.deleteExpense(expense.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Expense deleted')),
                            );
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
