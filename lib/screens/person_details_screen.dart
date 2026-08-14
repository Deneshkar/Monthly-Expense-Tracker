import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../widgets/loan_card.dart';
import '../utils/constants.dart';
import 'add_loan_screen.dart';
import 'record_repayment_screen.dart';

class PersonDetailsScreen extends StatelessWidget {
  final String personName;
  final String type; // 'borrowed' or 'lent'

  const PersonDetailsScreen({
    super.key,
    required this.personName,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final isBorrowed = type == 'borrowed';
    final typeColor = isBorrowed ? AppColors.error : AppColors.success;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(personName),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<LoanProvider>(
        builder: (context, provider, child) {
          // Get all loans for this person and type, case-insensitive
          final personLoans = provider.loans
              .where((l) => l.type == type && l.name.toLowerCase() == personName.toLowerCase())
              .toList();
              
          if (personLoans.isEmpty) {
            return const Center(child: Text('No loans found.'));
          }

          // Calculate total outstanding for this person
          double totalOutstanding = 0;
          for (var loan in personLoans) {
            totalOutstanding += (loan.amount - loan.paidAmount);
          }

          final activeLoans = personLoans.where((l) => !l.isRepaid && (l.amount - l.paidAmount) > 0).toList();
          final historyLoans = personLoans.where((l) => l.isRepaid || (l.amount - l.paidAmount) <= 0).toList();

          return CustomScrollView(
            slivers: [
              // Summary Header
              SliverToBoxAdapter(
                child: Container(
                  color: typeColor,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                  child: Column(
                    children: [
                      const Text(
                        'Total Outstanding',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rs. ${totalOutstanding.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Active Loans Section
              if (activeLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Text(
                      'ACTIVE LOANS',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildLoanItem(context, activeLoans[index], provider),
                    childCount: activeLoans.length,
                  ),
                ),
              ],

              // History Loans Section
              if (historyLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 32, 20, 8),
                    child: Text(
                      'HISTORY',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildLoanItem(context, historyLoans[index], provider),
                    childCount: historyLoans.length,
                  ),
                ),
              ],
              
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddLoanScreen(
                defaultType: type,
                existingLoan: Loan(
                  name: personName,
                  amount: 0,
                  date: DateTime.now(),
                  type: type,
                ),
              ),
            ),
          );
        },
        backgroundColor: typeColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoanItem(BuildContext context, Loan loan, LoanProvider provider) {
    return LoanCard(
      loan: loan,
      onEdit: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AddLoanScreen(
              defaultType: loan.type,
              existingLoan: loan,
            ),
          ),
        );
      },
      onDelete: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Loan'),
            content: const Text('Are you sure you want to delete this loan record?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  provider.deleteLoan(loan.id!);
                },
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onRecordRepayment: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => RecordRepaymentScreen(loan: loan),
          ),
        );
      },
    );
  }
}
