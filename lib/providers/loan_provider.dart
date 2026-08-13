import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../database/database_helper.dart';

class LoanProvider extends ChangeNotifier {
  List<Loan> _loans = [];
  List<Loan> get loans => _loans;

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

  // Load all loans from the database
  Future<void> loadAllLoans() async {
    if (_currentUserId == null) {
      _loans = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _loans = await DatabaseHelper.instance.readAllLoans(_currentUserId!);
    
    _isLoading = false;
    notifyListeners();
  }

  // Add a new loan
  Future<void> addLoan(Loan loan) async {
    if (_currentUserId == null) return;
    final loanWithUser = loan.copyWith(userId: _currentUserId);
    await DatabaseHelper.instance.createLoan(loanWithUser);
    await loadAllLoans();
  }

  // Delete a loan
  Future<void> deleteLoan(int id) async {
    await DatabaseHelper.instance.deleteLoan(id);
    await loadAllLoans();
  }

  // Update a loan
  Future<void> updateLoan(Loan loan) async {
    await DatabaseHelper.instance.updateLoan(loan);
    await loadAllLoans();
  }

  // Toggle repaid status
  Future<void> toggleRepaidStatus(Loan loan) async {
    final updatedLoan = loan.copyWith(isRepaid: !loan.isRepaid);
    await DatabaseHelper.instance.updateLoan(updatedLoan);
    await loadAllLoans();
  }

  // Get total borrowed
  double get totalBorrowed {
    double total = 0;
    for (var loan in _loans) {
      if (loan.type == 'borrowed' && !loan.isRepaid) {
        total += (loan.amount - loan.paidAmount);
      }
    }
    return total;
  }

  // Get total lent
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
