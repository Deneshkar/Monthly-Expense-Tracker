import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../database/database_helper.dart';

class LoanProvider extends ChangeNotifier {
  List<Loan> _loans = [];
  List<Loan> get loans => _loans;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  LoanProvider() {
    loadAllLoans();
  }

  // Load all loans from the database
  Future<void> loadAllLoans() async {
    _isLoading = true;
    notifyListeners();

    _loans = await DatabaseHelper.instance.readAllLoans();
    
    _isLoading = false;
    notifyListeners();
  }

  // Add a new loan
  Future<void> addLoan(Loan loan) async {
    await DatabaseHelper.instance.createLoan(loan);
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
        total += loan.amount;
      }
    }
    return total;
  }

  // Get total lent
  double get totalLent {
    double total = 0;
    for (var loan in _loans) {
      if (loan.type == 'lent' && !loan.isRepaid) {
        total += loan.amount;
      }
    }
    return total;
  }
}
