import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity_item.dart';
import '../utils/constants.dart';
import '../screens/transaction_details_screen.dart';

class ActivityCard extends StatelessWidget {
  final ActivityItem item;
  final String currencySymbol;

  const ActivityCard({
    super.key,
    required this.item,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    Color iconColor;
    Color amountColor;
    String prefix = '';
    
    switch (item.type) {
      case ActivityType.expense:
        iconColor = AppColors.error;
        amountColor = AppColors.error;
        prefix = '- ';
        break;
      case ActivityType.income:
        iconColor = AppColors.success;
        amountColor = AppColors.success;
        prefix = '+ ';
        break;
      case ActivityType.borrowed:
        iconColor = Colors.orange;
        amountColor = Colors.orange;
        prefix = '+ '; // borrowed money increases balance
        break;
      case ActivityType.lent:
        iconColor = AppColors.primary;
        amountColor = AppColors.primary;
        prefix = '- '; // lent money decreases balance
        break;
      case ActivityType.repayment:
        bool isRepaidTo = item.title.startsWith('Repaid to');
        iconColor = isRepaidTo ? AppColors.error : AppColors.success;
        amountColor = isRepaidTo ? AppColors.error : AppColors.success;
        prefix = isRepaidTo ? '- ' : '+ '; // repaying someone decreases balance, getting repaid increases
        break;
    }

    final now = DateTime.now();
    final difference = now.difference(item.date).inDays;
    String dateStr;
    if (difference == 0 && now.day == item.date.day) {
      dateStr = 'Today · ${DateFormat.jm().format(item.date)}';
    } else if (difference <= 1 && now.day != item.date.day) {
      dateStr = 'Yesterday · ${DateFormat.jm().format(item.date)}';
    } else {
      dateStr = DateFormat('MMM d, y · jm').format(item.date);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TransactionDetailsScreen(
                  item: item,
                  currencySymbol: currencySymbol,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(item.icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Pill badge for amount
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: amountColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$prefix$currencySymbol${item.amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: amountColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
