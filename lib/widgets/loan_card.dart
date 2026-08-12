import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../utils/constants.dart';

class LoanCard extends StatelessWidget {
  final Loan loan;
  final VoidCallback onDelete;
  final VoidCallback onToggleRepaid;

  const LoanCard({
    super.key,
    required this.loan,
    required this.onDelete,
    required this.onToggleRepaid,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBorrowed = loan.type == 'borrowed';
    final Color typeColor = loan.isRepaid 
        ? Colors.grey 
        : (isBorrowed ? AppColors.error : AppColors.success);
    final IconData typeIcon = isBorrowed ? Icons.arrow_downward : Icons.arrow_upward;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: typeColor.withOpacity(0.1),
          child: Icon(
            typeIcon,
            color: typeColor,
          ),
        ),
        title: Text(
          loan.name,
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 16,
            decoration: loan.isRepaid ? TextDecoration.lineThrough : null,
            color: loan.isRepaid ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              loan.reason != null && loan.reason!.isNotEmpty 
                ? loan.reason! 
                : (isBorrowed ? 'Borrowed' : 'Lent'),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat.yMMMd().format(loan.date),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rs. ${loan.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: typeColor,
                decoration: loan.isRepaid ? TextDecoration.lineThrough : null,
              ),
            ),
            Checkbox(
              value: loan.isRepaid,
              onChanged: (value) {
                onToggleRepaid();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.grey),
              onPressed: () {
                // Show confirmation before deleting
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Record'),
                    content: const Text('Are you sure you want to delete this record?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          onDelete();
                        },
                        child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
