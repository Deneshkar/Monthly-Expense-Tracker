import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/loan_provider.dart';
import '../widgets/person_summary_card.dart';
import 'person_details_screen.dart';

class LoansScreen extends StatefulWidget {
  final int initialTabIndex;
  const LoansScreen({super.key, this.initialTabIndex = 0});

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
      initialIndex: widget.initialTabIndex,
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
              Tab(text: 'I Borrowed'),
              Tab(text: 'I Lent'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search people...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
            ),
            
            Expanded(
              child: Consumer<LoanProvider>(
                builder: (context, loanProvider, child) {
                  if (loanProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allFilteredLoans = loanProvider.loans.where((l) {
                    return l.name.toLowerCase().contains(_searchQuery);
                  }).toList();

                  final borrowedLoans = allFilteredLoans.where((l) => l.type == 'borrowed').toList();
                  final lentLoans = allFilteredLoans.where((l) => l.type == 'lent').toList();

                  return TabBarView(
                    children: [
                      // Borrowed Tab
                      _buildPersonList(context, borrowedLoans, 'No borrowed money matches your criteria.', 'borrowed'),
                      
                      // Lent Tab
                      _buildPersonList(context, lentLoans, 'No lent money matches your criteria.', 'lent'),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonList(BuildContext context, List loans, String emptyMessage, String defaultType) {
    if (loans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text(
                emptyMessage,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the + button to add your first transaction.',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Group loans by person name (case-insensitive)
    final Map<String, List<dynamic>> groupedLoans = {};
    for (var loan in loans) {
      final nameKey = loan.name.toLowerCase();
      if (!groupedLoans.containsKey(nameKey)) {
        groupedLoans[nameKey] = [];
      }
      groupedLoans[nameKey]!.add(loan);
    }

    // Process into Active and History groups
    final List<Map<String, dynamic>> activePeople = [];
    final List<Map<String, dynamic>> historyPeople = [];

    groupedLoans.forEach((key, personLoans) {
      // Find the original properly capitalized name
      final originalName = personLoans.first.name;
      
      double totalOutstanding = 0;
      for (var loan in personLoans) {
        totalOutstanding += (loan.amount - loan.paidAmount);
      }

      final personData = {
        'name': originalName,
        'outstanding': totalOutstanding,
      };

      if (totalOutstanding > 0) {
        activePeople.add(personData);
      } else {
        historyPeople.add(personData);
      }
    });

    // Sort by name
    activePeople.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    historyPeople.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));

    return ListView(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      children: [
        if (activePeople.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'ACTIVE',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...activePeople.map((p) => PersonSummaryCard(
                personName: p['name'],
                totalOutstanding: p['outstanding'],
                type: defaultType,
                isHistory: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PersonDetailsScreen(
                        personName: p['name'],
                        type: defaultType,
                      ),
                    ),
                  );
                },
              )),
        ],

        if (historyPeople.isNotEmpty) ...[
          const Padding(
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
          ...historyPeople.map((p) => PersonSummaryCard(
                personName: p['name'],
                totalOutstanding: p['outstanding'],
                type: defaultType,
                isHistory: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PersonDetailsScreen(
                        personName: p['name'],
                        type: defaultType,
                      ),
                    ),
                  );
                },
              )),
        ],
      ],
    );
  }
}
