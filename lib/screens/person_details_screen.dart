import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import 'add_loan_screen.dart';
import 'record_repayment_screen.dart';
import 'lump_sum_payment_screen.dart';

class PersonDetailsScreen extends StatelessWidget {
  final String personName;
  final String type;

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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer2<LoanProvider, SettingsProvider>(
        builder: (context, provider, settingsProvider, child) {
          final currencySymbol = getCurrencySymbol(settingsProvider.currency);
          final personLoans = provider.loans
              .where((l) => l.type == type && l.name.toLowerCase() == personName.toLowerCase())
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (personLoans.isEmpty) {
            return _buildEmptyState(context, typeColor);
          }

          double totalLent = 0;
          double totalReturned = 0;
          for (var loan in personLoans) {
            totalLent += loan.amount;
            totalReturned += loan.paidAmount;
          }
          final double totalOutstanding = totalLent - totalReturned;

          final activeLoans = personLoans.where((l) => !l.isRepaid && (l.amount - l.paidAmount) > 0).toList();
          final settledLoans = personLoans.where((l) => l.isRepaid || (l.amount - l.paidAmount) <= 0).toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: typeColor,
                foregroundColor: Colors.white,
                title: Text(
                  personName,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: typeColor,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          isBorrowed ? 'You Owe' : 'Outstanding Balance',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: Colors.white70,
                            fontSize: AppTypography.footnote,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$currencySymbol${totalOutstanding.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _SummaryPill(
                              label: isBorrowed ? 'Borrowed' : 'Lent',
                              amount: totalLent,
                              currencySymbol: currencySymbol,
                            ),
                            const SizedBox(width: 10),
                            _SummaryPill(
                              label: isBorrowed ? 'Repaid' : 'Returned',
                              amount: totalReturned,
                              currencySymbol: currencySymbol,
                            ),
                          ],
                        ),
                        if (totalOutstanding > 0) ...[
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => LumpSumPaymentScreen(
                                    personName: personName,
                                    type: type,
                                    currencySymbol: currencySymbol,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(AppRadius.medium),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    isBorrowed ? 'Pay Debt' : 'Receive Payment',
                                    style: const TextStyle(
                                      fontFamily: AppTypography.fontFamily,
                                      color: Colors.white,
                                      fontSize: AppTypography.footnote,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              if (activeLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Text(
                      'ACTIVE TRANSACTIONS',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.caption1,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryLabel,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _TransactionCard(
                      loan: activeLoans[index],
                      typeColor: typeColor,
                      isBorrowed: isBorrowed,
                      currencySymbol: currencySymbol,
                      onEdit: () => _openEdit(context, activeLoans[index]),
                      onDelete: () => _confirmDelete(context, activeLoans[index], provider, currencySymbol),
                      onRepayment: () => _openRepayment(context, activeLoans[index], currencySymbol),
                    ),
                    childCount: activeLoans.length,
                  ),
                ),
              ],

              if (settledLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Text(
                      'SETTLED',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.caption1,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryLabel,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _TransactionCard(
                      loan: settledLoans[index],
                      typeColor: AppColors.systemGray,
                      isBorrowed: isBorrowed,
                      isSettled: true,
                      currencySymbol: currencySymbol,
                      onEdit: () => _openEdit(context, settledLoans[index]),
                      onDelete: () => _confirmDelete(context, settledLoans[index], provider, currencySymbol),
                      onRepayment: () => _openRepayment(context, settledLoans[index], currencySymbol),
                    ),
                    childCount: settledLoans.length,
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddLoanScreen(lockedPersonName: personName, lockedPersonType: type),
            ),
          );
        },
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Transaction',
          style: TextStyle(fontFamily: AppTypography.fontFamily, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmptyState(BuildContext context, Color typeColor) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(personName),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_rounded, size: 56, color: AppColors.systemGray4),
              const SizedBox(height: 16),
              const Text(
                'No transactions yet.',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.title3,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap "Add Transaction" to record the first transaction.',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.subhead,
                  color: AppColors.secondaryLabel,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddLoanScreen(lockedPersonName: personName, lockedPersonType: type),
            ),
          );
        },
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Transaction'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _openEdit(BuildContext context, Loan loan) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => AddLoanScreen(existingLoan: loan)),
    );
  }

  void _openRepayment(BuildContext context, Loan loan, String currencySymbol) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => RecordRepaymentScreen(loan: loan, currencySymbol: currencySymbol)),
    );
  }

  void _confirmDelete(BuildContext context, Loan loan, LoanProvider provider, String currencySymbol) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Delete this transaction of $currencySymbol${loan.amount.toStringAsFixed(2)} on '
          '${DateFormat.yMMMd().format(loan.date)}? This cannot be undone.',
        ),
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
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final double amount;
  final String currencySymbol;

  const _SummaryPill({required this.label, required this.amount, this.currencySymbol = 'Rs. '});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: Colors.white70,
              fontSize: AppTypography.caption2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$currencySymbol${amount.toStringAsFixed(0)}',
            style: const TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final Loan loan;
  final Color typeColor;
  final bool isBorrowed;
  final bool isSettled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRepayment;
  final String currencySymbol;

  const _TransactionCard({
    required this.loan,
    required this.typeColor,
    required this.isBorrowed,
    this.isSettled = false,
    required this.onEdit,
    required this.onDelete,
    required this.onRepayment,
    this.currencySymbol = 'Rs. ',
  });

  @override
  Widget build(BuildContext context) {
    final double remaining = loan.amount - loan.paidAmount;
    final double progress = loan.amount > 0 ? (loan.paidAmount / loan.amount).clamp(0.0, 1.0) : 0.0;
    final Color cardAccent = isSettled ? AppColors.systemGray : typeColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date badge
              Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: cardAccent.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('MMM').format(loan.date).toUpperCase(),
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: cardAccent,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      DateFormat('d').format(loan.date),
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cardAccent,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isBorrowed ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                          size: 14,
                          color: cardAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBorrowed ? 'Borrowed' : 'Lent',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: AppTypography.footnote,
                            fontWeight: FontWeight.w600,
                            color: cardAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currencySymbol${loan.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isSettled ? AppColors.systemGray : Theme.of(context).colorScheme.onSurface,
                        decoration: isSettled ? TextDecoration.lineThrough : null,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (loan.reason != null && loan.reason!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        loan.reason!,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.caption1,
                          color: AppColors.secondaryLabel,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded, color: AppColors.systemGray, size: 20),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ]),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: AppColors.error)),
                    ]),
                  ),
                ],
              ),
            ],
          ),

          if (!isSettled && loan.paidAmount > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: AppColors.systemGray6,
                valueColor: AlwaysStoppedAnimation<Color>(typeColor),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$currencySymbol${loan.paidAmount.toStringAsFixed(2)} returned  ·  $currencySymbol${remaining.toStringAsFixed(2)} remaining',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: AppTypography.caption2,
                color: AppColors.secondaryLabel,
              ),
            ),
          ],

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 6),

          if (isSettled)
            Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                const SizedBox(width: 6),
                const Text(
                  'Settled',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                    fontSize: AppTypography.footnote,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onRepayment,
                  icon: const Icon(Icons.history_rounded, size: 15),
                  label: const Text('History', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.secondaryLabel,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$currencySymbol${remaining.toStringAsFixed(2)} due',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.caption2,
                      fontWeight: FontWeight.w600,
                      color: typeColor,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onRepayment,
                  icon: const Icon(Icons.add_rounded, size: 15),
                  label: Flexible(
                    child: Text(
                      isBorrowed ? 'Record Repayment' : 'Record Return',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: typeColor,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
