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
        iconColor = AppColors.systemOrange;
        amountColor = AppColors.systemOrange;
        prefix = '+ ';
        break;
      case ActivityType.lent:
        iconColor = AppColors.primary;
        amountColor = AppColors.primary;
        prefix = '- ';
        break;
      case ActivityType.repayment:
        bool isRepaidTo = item.title.startsWith('Repaid to');
        iconColor = isRepaidTo ? AppColors.error : AppColors.success;
        amountColor = isRepaidTo ? AppColors.error : AppColors.success;
        prefix = isRepaidTo ? '- ' : '+ ';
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
      dateStr = DateFormat('MMM d · jm').format(item.date);
    }

    return GestureDetector(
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
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(item.icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: AppTypography.subhead,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      fontSize: AppTypography.footnote,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$prefix$currencySymbol${item.amount.toStringAsFixed(0)}',
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontWeight: FontWeight.w600,
                fontSize: AppTypography.subhead,
                color: amountColor,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray4, size: 20),
          ],
        ),
      ),
    );
  }
}
