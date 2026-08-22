import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../database/database_helper.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  List<Expense> get expenses => _expenses;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int? _currentUserId;

  // We no longer load automatically in constructor since we need userId
  ExpenseProvider();

  void updateUserId(int? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      loadAllExpenses();
    }
  }

  // Load all expenses from the database
  Future<void> loadAllExpenses() async {
    if (_currentUserId == null) {
      _expenses = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _expenses = await DatabaseHelper.instance.readAllExpenses(_currentUserId!);
    
    _isLoading = false;
    notifyListeners();
  }

  // Add a new expense
  Future<void> addExpense(Expense expense) async {
    if (_currentUserId == null) return;
    final expWithUser = expense.copyWith(userId: _currentUserId);
    await DatabaseHelper.instance.create(expWithUser);
    // Reload the list to keep it sorted and fresh
    await loadAllExpenses();
  }

  // Delete an expense
  Future<void> deleteExpense(int id) async {
    await DatabaseHelper.instance.delete(id);
    await loadAllExpenses();
  }

  // Update an expense
  Future<void> updateExpense(Expense expense) async {
    await DatabaseHelper.instance.update(expense);
    await loadAllExpenses();
  }

  // Clear all expenses
  Future<void> clearAllExpenses() async {
    if (_currentUserId == null) return;
    await DatabaseHelper.instance.clearAll(_currentUserId!);
    _expenses.clear();
    notifyListeners();
  }

  // --- Helper Getters for UI ---

  // Get total spent in a specific month
  double getTotalForMonth(int year, int month) {
    double total = 0;
    for (var expense in _expenses) {
      if (!expense.isIncome && expense.date.year == year && expense.date.month == month) {
        total += expense.amount;
      }
    }
    return total;
  }

  // Get total income in a specific month
  double getIncomeForMonth(int year, int month) {
    double total = 0;
    for (var expense in _expenses) {
      if (expense.isIncome && expense.date.year == year && expense.date.month == month) {
        total += expense.amount;
      }
    }
    return total;
  }

  // Get total spent in current month
  double get currentMonthTotal {
    final now = DateTime.now();
    return getTotalForMonth(now.year, now.month);
  }

  // Get total income in current month
  double get currentMonthIncome {
    final now = DateTime.now();
    return getIncomeForMonth(now.year, now.month);
  }

  // Get recent expenses (e.g., top 5)
  List<Expense> get recentExpenses {
    if (_expenses.length <= 5) return _expenses;
    return _expenses.sublist(0, 5);
  }

  // Get total lifetime expenses
  double get totalLifetimeExpenses {
    double total = 0;
    for (var expense in _expenses) {
      if (!expense.isIncome) {
        total += expense.amount;
      }
    }
    return total;
  }

  // Get total lifetime income
  double get totalLifetimeIncome {
    double total = 0;
    for (var expense in _expenses) {
      if (expense.isIncome) {
        total += expense.amount;
      }
    }
    return total;
  }

  // --- Chart Helpers ---

  // Get current month's expenses grouped by category
  Map<String, double> getCategoryTotalsForCurrentMonth() {
    final now = DateTime.now();
    Map<String, double> totals = {};
    
    for (var expense in _expenses) {
      if (!expense.isIncome && expense.date.year == now.year && expense.date.month == now.month) {
        totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
      }
    }
    return totals;
  }

  // Get highest spending category for current month
  String get highestSpendingCategory {
    final totals = getCategoryTotalsForCurrentMonth();
    if (totals.isEmpty) return 'None';
    
    String topCategory = totals.keys.first;
    double maxAmount = totals[topCategory]!;
    
    totals.forEach((key, value) {
      if (value > maxAmount) {
        topCategory = key;
        maxAmount = value;
      }
    });
    
    return topCategory;
  }

  // --- Date Filtering Helpers for Reports ---
  
  List<Expense> getExpensesForCurrentWeek() {
    final now = DateTime.now();
    // Assuming week starts on Monday
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    return _expenses.where((e) => !e.isIncome && e.date.isAfter(startOfDay.subtract(const Duration(seconds: 1)))).toList();
  }

  List<Expense> getExpensesForCurrentMonth() {
    final now = DateTime.now();
    return _expenses.where((e) => !e.isIncome && e.date.year == now.year && e.date.month == now.month).toList();
  }

  List<Expense> getExpensesForCurrentYear() {
    final now = DateTime.now();
    return _expenses.where((e) => !e.isIncome && e.date.year == now.year).toList();
  }
}
