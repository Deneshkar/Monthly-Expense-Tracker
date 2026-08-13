import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/loan_provider.dart';
import '../widgets/loan_card.dart';
import 'add_loan_screen.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, pending, repaid
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search by name or reason...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.white70),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                )
              : const Text('Loans & Debts'),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                    _searchQuery = '';
                  }
                });
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                setState(() {
                  _filterStatus = value;
                });
              },
              icon: const Icon(Icons.filter_list),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'all',
                  child: Row(
                    children: [
                      Icon(Icons.all_inclusive, color: _filterStatus == 'all' ? Theme.of(context).colorScheme.primary : null),
                      const SizedBox(width: 8),
                      const Text('All'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'pending',
                  child: Row(
                    children: [
                      Icon(Icons.pending_actions, color: _filterStatus == 'pending' ? Theme.of(context).colorScheme.primary : null),
                      const SizedBox(width: 8),
                      const Text('Pending Only'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'repaid',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: _filterStatus == 'repaid' ? Theme.of(context).colorScheme.primary : null),
                      const SizedBox(width: 8),
                      const Text('Repaid Only'),
                    ],
                  ),
                ),
              ],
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

            final allFilteredLoans = loanProvider.loans.where((l) {
              bool matchesSearch = l.name.toLowerCase().contains(_searchQuery) ||
                  (l.reason?.toLowerCase().contains(_searchQuery) ?? false);
              
              bool matchesFilter = true;
              if (_filterStatus == 'pending') {
                matchesFilter = !l.isRepaid;
              } else if (_filterStatus == 'repaid') {
                matchesFilter = l.isRepaid;
              }

              return matchesSearch && matchesFilter;
            }).toList();

            final borrowedLoans = allFilteredLoans.where((l) => l.type == 'borrowed').toList();
            final lentLoans = allFilteredLoans.where((l) => l.type == 'lent').toList();

            return TabBarView(
              children: [
                // Borrowed Tab
                _buildLoanList(context, borrowedLoans, loanProvider, 'No borrowed money matches your criteria.', 'borrowed'),
                
                // Lent Tab
                _buildLoanList(context, lentLoans, loanProvider, 'No lent money matches your criteria.', 'lent'),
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
              if (_searchQuery.isEmpty && _filterStatus == 'all') ...[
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

