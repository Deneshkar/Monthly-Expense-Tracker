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
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  final tabIndex = DefaultTabController.of(context).index;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddLoanScreen(
                        defaultType: tabIndex == 0 ? 'borrowed' : 'lent',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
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
                _buildLoanList(context, borrowedLoans, loanProvider, 'You haven\'t borrowed any money.', 'borrowed'),
                
                // Lent Tab
                _buildLoanList(context, lentLoans, loanProvider, 'You haven\'t lent any money.', 'lent'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoanList(BuildContext context, List loans, LoanProvider provider, String emptyMessage, String defaultType) {
    if (loans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                emptyMessage,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddLoanScreen(defaultType: defaultType),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: Text(defaultType == 'borrowed' ? 'Add Borrowed Money' : 'Add Lent Money'),
              ),
            ],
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
          onTap: () {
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
            provider.deleteLoan(loan.id!);
          },
          onToggleRepaid: () {
            provider.toggleRepaidStatus(loan);
          },
        );
      },
    );
  }
}

