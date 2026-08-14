import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Consumer<LoanProvider>(
        builder: (context, provider, child) {
          // All loan transactions for this person & type
          final personLoans = provider.loans
              .where((l) =>
                  l.type == type &&
                  l.name.toLowerCase() == personName.toLowerCase())
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date)); // newest first

          if (personLoans.isEmpty) {
            return _buildEmptyState(context, typeColor);
          }

          // ── Aggregated figures ──
          double totalLent = 0;
          double totalReturned = 0;
          for (var loan in personLoans) {
            totalLent += loan.amount;
            totalReturned += loan.paidAmount;
          }
          final double totalOutstanding = totalLent - totalReturned;

          final activeLoans = personLoans
              .where((l) => !l.isRepaid && (l.amount - l.paidAmount) > 0)
              .toList();
          final settledLoans = personLoans
              .where((l) => l.isRepaid || (l.amount - l.paidAmount) <= 0)
              .toList();

          return CustomScrollView(
            slivers: [
              // ── Sticky Header ──
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: typeColor,
                foregroundColor: Colors.white,
                title: Text(personName),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: typeColor,
                    padding: const EdgeInsets.fromLTRB(20, 90, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          isBorrowed ? 'You Owe' : 'Outstanding Balance',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rs. ${totalOutstanding.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // ── Three summary pills ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _SummaryPill(
                              label: isBorrowed ? 'Borrowed' : 'Lent',
                              amount: totalLent,
                            ),
                            const SizedBox(width: 10),
                            _SummaryPill(
                              label: isBorrowed ? 'Repaid' : 'Returned',
                              amount: totalReturned,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Active Transactions ──
              if (activeLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: _SectionHeader(title: 'ACTIVE TRANSACTIONS'),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _TransactionCard(
                      loan: activeLoans[index],
                      typeColor: typeColor,
                      isBorrowed: isBorrowed,
                      onEdit: () => _openEdit(context, activeLoans[index]),
                      onDelete: () => _confirmDelete(context, activeLoans[index], provider),
                      onRepayment: () => _openRepayment(context, activeLoans[index]),
                    ),
                    childCount: activeLoans.length,
                  ),
                ),
              ],

              // ── Settled Transactions ──
              if (settledLoans.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: _SectionHeader(title: 'SETTLED'),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _TransactionCard(
                      loan: settledLoans[index],
                      typeColor: Colors.grey,
                      isBorrowed: isBorrowed,
                      isSettled: true,
                      onEdit: () => _openEdit(context, settledLoans[index]),
                      onDelete: () => _confirmDelete(context, settledLoans[index], provider),
                      onRepayment: () => _openRepayment(context, settledLoans[index]),
                    ),
                    childCount: settledLoans.length,
                  ),
                ),
              ],

              // Bottom padding for FAB
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),

      // ── FAB: Add Transaction ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddLoanScreen(
                lockedPersonName: personName,
                lockedPersonType: type,
              ),
            ),
          );
        },
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Transaction',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmptyState(BuildContext context, Color typeColor) {
    return Scaffold(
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
              Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text(
                'No transactions yet.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap "Add Transaction" to record the first transaction.',
                style: TextStyle(color: Colors.grey.shade600),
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
              builder: (context) => AddLoanScreen(
                lockedPersonName: personName,
                lockedPersonType: type,
              ),
            ),
          );
        },
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _openEdit(BuildContext context, Loan loan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddLoanScreen(existingLoan: loan),
      ),
    );
  }

  void _openRepayment(BuildContext context, Loan loan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RecordRepaymentScreen(loan: loan),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Loan loan, LoanProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Delete this transaction of Rs. ${loan.amount.toStringAsFixed(2)} on '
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

// ── Section Header ──────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

// ── Summary Pill ────────────────────────────────────────────────
class _SummaryPill extends StatelessWidget {
  final String label;
  final double amount;

  const _SummaryPill({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Individual Transaction Card ─────────────────────────────────
class _TransactionCard extends StatelessWidget {
  final Loan loan;
  final Color typeColor;
  final bool isBorrowed;
  final bool isSettled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRepayment;

  const _TransactionCard({
    required this.loan,
    required this.typeColor,
    required this.isBorrowed,
    this.isSettled = false,
    required this.onEdit,
    required this.onDelete,
    required this.onRepayment,
  });

  @override
  Widget build(BuildContext context) {
    final double remaining = loan.amount - loan.paidAmount;
    final double progress = loan.amount > 0
        ? (loan.paidAmount / loan.amount).clamp(0.0, 1.0)
        : 0.0;

    final Color cardAccent = isSettled ? Colors.grey : typeColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: cardAccent, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Row 1: Date + Amount + Menu ──
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cardAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMM').format(loan.date).toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: cardAccent,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        DateFormat('d').format(loan.date),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: cardAccent,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        DateFormat('yyyy').format(loan.date),
                        style: TextStyle(
                          fontSize: 10,
                          color: cardAccent.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Middle: type label + reason
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isBorrowed ? Icons.arrow_downward : Icons.arrow_upward,
                            size: 14,
                            color: cardAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isBorrowed ? 'Borrowed' : 'Lent',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: cardAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rs. ${loan.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSettled ? Colors.grey : null,
                          decoration: isSettled ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (loan.reason != null && loan.reason!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          loan.reason!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // ⋮ Menu
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.grey.shade500, size: 20),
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

            // ── Progress bar (if partially paid) ──
            if (!isSettled && loan.paidAmount > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(typeColor),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Rs. ${loan.paidAmount.toStringAsFixed(2)} returned  •  Rs. ${remaining.toStringAsFixed(2)} remaining',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],

            // ── Bottom action row ──
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),

            if (isSettled)
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                  const SizedBox(width: 6),
                  const Text(
                    'Settled',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: onRepayment,
                    icon: const Icon(Icons.history, size: 15),
                    label: const Text('History', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  // Remaining chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Rs. ${remaining.toStringAsFixed(2)} due',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: typeColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: onRepayment,
                    icon: const Icon(Icons.add, size: 15),
                    label: Text(
                      isBorrowed ? 'Record Repayment' : 'Record Return',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
      ),
    );
  }
}
