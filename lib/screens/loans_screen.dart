import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/loan_provider.dart';
import '../widgets/loan_card.dart';
import 'add_loan_screen.dart';

class LoansScreen extends StatelessWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Loans & Debts'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Money I Borrowed'),
              Tab(text: 'Money I Lent'),
            ],
          ),
        ),
        body: Consumer<LoanProvider>(
          builder: (context, loanProvider, child) {
            if (loanProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final borrowedLoans = loanProvider.loans.where((l) => l.type == 'borrowed').toList();
            final lentLoans = loanProvider.loans.where((l) => l.type == 'lent').toList();

            return TabBarView(
              children: [
                // Borrowed Tab
                _buildLoanList(context, borrowedLoans, loanProvider, 'You haven\'t borrowed any money.'),
                
                // Lent Tab
                _buildLoanList(context, lentLoans, loanProvider, 'You haven\'t lent any money.'),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AddLoanScreen()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildLoanList(BuildContext context, List loans, LoanProvider provider, String emptyMessage) {
    if (loans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            emptyMessage,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return LoanCard(
          loan: loan,
          onDelete: () {
            provider.deleteLoan(loan.id!);
          },
        );
      },
    );
  }
}
