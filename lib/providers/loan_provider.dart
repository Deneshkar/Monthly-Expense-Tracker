import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../models/repayment.dart';
import '../database/database_helper.dart';

class LoanProvider extends ChangeNotifier {
  List<Loan> _loans = [];
  List<Loan> get loans => _loans;

  List<Repayment> _allRepayments = [];
  List<Repayment> get allRepayments => _allRepayments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int? _currentUserId;

  LoanProvider();

  void updateUserId(int? userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      loadAllLoans();
    }
  }

  Future<void> loadAllLoans() async {
    if (_currentUserId == null) {
      _loans = [];
      _allRepayments = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    _loans = await DatabaseHelper.instance.readAllLoans(_currentUserId!);
    // Load all repayments for this user
    _allRepayments = [];
    for (var loan in _loans) {
      final reps = await DatabaseHelper.instance.readRepaymentsByLoan(loan.id!);
      _allRepayments.addAll(reps);
    }
    // Sort repayments by date descending
    _allRepayments.sort((a, b) => b.date.compareTo(a.date));

    _isLoading = false;
    notifyListeners();
  }

  // Add a new loan (paidAmount always starts at 0)
  Future<void> addLoan(Loan loan) async {
    if (_currentUserId == null) return;
    final loanWithUser = loan.copyWith(userId: _currentUserId, paidAmount: 0.0);
    await DatabaseHelper.instance.createLoan(loanWithUser);
    await loadAllLoans();
  }

  // Delete a loan (cascade deletes repayments in DB)
  Future<void> deleteLoan(int id) async {
    await DatabaseHelper.instance.deleteLoan(id);
    await loadAllLoans();
  }

  // Edit loan info (name, amount, reason, date) — does NOT touch paidAmount
  Future<void> updateLoan(Loan loan) async {
    await DatabaseHelper.instance.updateLoan(loan);
    await loadAllLoans();
  }

  /// Records a partial or full repayment for a loan.
  /// Automatically marks loan as fully repaid if paidAmount reaches total amount.
  Future<void> addRepayment(Loan loan, double amount, DateTime date, String? note) async {
    if (_currentUserId == null) return;

    // Save repayment record to history
    final repayment = Repayment(
      loanId: loan.id!,
      userId: _currentUserId,
      amount: amount,
      date: date,
      note: note,
    );
    await DatabaseHelper.instance.createRepayment(repayment);

    // Update loan's cumulative paidAmount
    final newPaidAmount = (loan.paidAmount + amount).clamp(0.0, loan.amount);
    final isNowFullyRepaid = newPaidAmount >= loan.amount;
    final updatedLoan = loan.copyWith(
      paidAmount: newPaidAmount,
      isRepaid: isNowFullyRepaid,
    );
    await DatabaseHelper.instance.updateLoan(updatedLoan);
    await loadAllLoans();
  }

  /// Marks a loan as fully repaid instantly.
  /// Records the remaining outstanding amount as the final repayment.
  Future<void> markFullyRepaid(Loan loan) async {
    if (_currentUserId == null) return;

    final remaining = loan.amount - loan.paidAmount;
    if (remaining > 0) {
      // Record the final repayment for full history
      final finalRepayment = Repayment(
        loanId: loan.id!,
        userId: _currentUserId,
        amount: remaining,
        date: DateTime.now(),
        note: 'Marked as fully repaid',
      );
      await DatabaseHelper.instance.createRepayment(finalRepayment);
    }

    final updatedLoan = loan.copyWith(paidAmount: loan.amount, isRepaid: true);
    await DatabaseHelper.instance.updateLoan(updatedLoan);
    await loadAllLoans();
  }

  /// Returns the repayment history for a specific loan.
  Future<List<Repayment>> getRepaymentsForLoan(int loanId) async {
    return DatabaseHelper.instance.readRepaymentsByLoan(loanId);
  }

  // --- Dashboard Computed Values ---

  /// Outstanding borrowed amount (money you still owe someone).
  /// Formula: Remaining = Budget - Spent + Borrowed - Lent
  double get totalBorrowed {
    double total = 0;
    for (var loan in _loans) {
      if (loan.type == 'borrowed' && !loan.isRepaid) {
        total += (loan.amount - loan.paidAmount);
      }
    }
    return total;
  }

  /// Outstanding lent amount (money others still owe you).
  double get totalLent {
    double total = 0;
    for (var loan in _loans) {
      if (loan.type == 'lent' && !loan.isRepaid) {
        total += (loan.amount - loan.paidAmount);
      }
    }
    return total;
  }
}
