import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/loan_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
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
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // iOS-style Large Title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Loans & Debts',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: AppTypography.largeTitle,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.37,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                    border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                  ),
                  child: TextField(
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.body,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search people...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      prefixIcon: Icon(Icons.search_rounded, color: AppColors.systemGray, size: 20),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),
              ),

              // iOS-style Segmented Control for Filter
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray6,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Row(
                    children: [
                      _buildFilterTab('All', 'all'),
                      _buildFilterTab('Pending', 'pending'),
                      _buildFilterTab('Repaid', 'repaid'),
                    ],
                  ),
                ),
              ),

              // Tab Bar
              Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
            ),
          ),
                child: const TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.secondaryLabel,
                  labelStyle: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: AppTypography.subhead,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: AppTypography.subhead,
                    fontWeight: FontWeight.w500,
                  ),
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 2,
                  tabs: [
                    Tab(text: 'I Borrowed'),
                    Tab(text: 'I Lent'),
                  ],
                ),
              ),

              // Tab Content
              Expanded(
                child: Consumer2<LoanProvider, SettingsProvider>(
                  builder: (context, loanProvider, settingsProvider, child) {
                    if (loanProvider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final currencySymbol = getCurrencySymbol(settingsProvider.currency);

                    final allFilteredLoans = loanProvider.loans.where((l) {
                      final matchesSearch = l.name.toLowerCase().contains(_searchQuery);
                      final matchesFilter = _filterStatus == 'all' ||
                          (_filterStatus == 'pending' && !l.isRepaid && (l.amount - l.paidAmount) > 0) ||
                          (_filterStatus == 'repaid' && (l.isRepaid || (l.amount - l.paidAmount) <= 0));
                      return matchesSearch && matchesFilter;
                    }).toList();

                    final borrowedLoans = allFilteredLoans.where((l) => l.type == 'borrowed').toList();
                    final lentLoans = allFilteredLoans.where((l) => l.type == 'lent').toList();

                    return TabBarView(
                      children: [
                        _buildPersonList(context, borrowedLoans, 'No borrowed money matches your criteria.', 'borrowed', currencySymbol),
                        _buildPersonList(context, lentLoans, 'No lent money matches your criteria.', 'lent', currencySymbol),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label, String value) {
    final isSelected = _filterStatus == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _filterStatus = value;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.small - 1),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: AppTypography.footnote,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.secondaryLabel,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonList(BuildContext context, List loans, String emptyMessage, String defaultType, String currencySymbol) {
    if (loans.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_rounded, size: 56, color: AppColors.systemGray4),
              const SizedBox(height: 16),
              Text(
                emptyMessage,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.body,
                  color: AppColors.secondaryLabel,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the + button to add your first transaction.',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.footnote,
                  color: AppColors.systemGray,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final Map<String, List<dynamic>> groupedLoans = {};
    for (var loan in loans) {
      final nameKey = loan.name.toLowerCase();
      if (!groupedLoans.containsKey(nameKey)) {
        groupedLoans[nameKey] = [];
      }
      groupedLoans[nameKey]!.add(loan);
    }

    final List<Map<String, dynamic>> activePeople = [];
    final List<Map<String, dynamic>> historyPeople = [];

    groupedLoans.forEach((key, personLoans) {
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
                fontFamily: AppTypography.fontFamily,
                fontSize: AppTypography.caption1,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...activePeople.map((p) => PersonSummaryCard(
                personName: p['name'],
                totalOutstanding: p['outstanding'],
                type: defaultType,
                isHistory: false,
                currencySymbol: currencySymbol,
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
            padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              'HISTORY',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: AppTypography.caption1,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...historyPeople.map((p) => PersonSummaryCard(
                personName: p['name'],
                totalOutstanding: p['outstanding'],
                type: defaultType,
                isHistory: true,
                currencySymbol: currencySymbol,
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
