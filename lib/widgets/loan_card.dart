import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../utils/constants.dart';

class LoanCard extends StatelessWidget {
  final Loan loan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRecordRepayment;

  const LoanCard({
    super.key,
    required this.loan,
    required this.onEdit,
    required this.onDelete,
    required this.onRecordRepayment,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBorrowed = loan.type == 'borrowed';
    final double remaining = loan.amount - loan.paidAmount;
    final double progress = loan.amount > 0
        ? (loan.paidAmount / loan.amount).clamp(0.0, 1.0)
        : 0.0;
    final String percentage = (progress * 100).toStringAsFixed(0);

    // Colors
    final Color typeColor = isBorrowed ? AppColors.error : AppColors.success;
    final Color statusColor = loan.isRepaid
        ? AppColors.success
        : (loan.paidAmount > 0 ? AppColors.warning : AppColors.error);

    // Labels
    final String returnLabel = isBorrowed ? 'Repaid' : 'Returned';
    final String typeLabel = isBorrowed ? 'Borrowed' : 'Lent';

    // Status
    String statusText;
    IconData statusIcon;
    if (loan.isRepaid) {
      statusText = 'Fully Repaid';
      statusIcon = Icons.check_circle;
    } else if (loan.paidAmount > 0) {
      statusText = 'Partially Paid';
      statusIcon = Icons.timelapse;
    } else {
      statusText = 'Outstanding';
      statusIcon = Icons.schedule;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ── Colored top bar ──
          Container(height: 4, color: typeColor),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: typeColor.withOpacity(0.12),
                      child: Icon(
                        isBorrowed ? Icons.arrow_downward : Icons.arrow_upward,
                        color: typeColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              decoration: loan.isRepaid
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: loan.isRepaid ? Colors.grey : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$typeLabel • ${DateFormat.yMMMd().format(loan.date)}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          if (loan.reason != null && loan.reason!.isNotEmpty)
                            Text(
                              loan.reason!,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    // ⋮ Menu
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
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
                            Text('Edit Loan'),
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

                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // ── Amount breakdown ──
                _AmountRow(label: 'Total Amount', amount: loan.amount),
                const SizedBox(height: 6),
                _AmountRow(label: returnLabel, amount: loan.paidAmount, color: AppColors.success),
                const SizedBox(height: 6),
                _AmountRow(
                  label: 'Remaining',
                  amount: remaining,
                  color: loan.isRepaid ? Colors.grey : typeColor,
                  bold: true,
                ),

                // ── Progress bar ──
                if (loan.paidAmount > 0 || loan.isRepaid) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        loan.isRepaid ? AppColors.success : typeColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$percentage% $returnLabel',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // ── Status + Action ──
                if (loan.isRepaid)
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success, size: 18),
                      const SizedBox(width: 6),
                      const Text(
                        '✓ Fully Repaid',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: onRecordRepayment,
                        icon: const Icon(Icons.history, size: 16),
                        label: const Text(
                          'History',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      // Status chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      // Record Repayment button
                      TextButton.icon(
                        onPressed: onRecordRepayment,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Record Repayment',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: typeColor,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color? color;
  final bool bold;

  const _AmountRow({
    required this.label,
    required this.amount,
    this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 13,
          ),
        ),
        Text(
          'Rs. ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            color: color ?? Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}
