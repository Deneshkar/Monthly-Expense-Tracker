import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PersonSummaryCard extends StatelessWidget {
  final String personName;
  final double totalOutstanding;
  final String type;
  final VoidCallback onTap;
  final bool isHistory;
  final String currencySymbol;

  const PersonSummaryCard({
    super.key,
    required this.personName,
    required this.totalOutstanding,
    required this.type,
    required this.onTap,
    this.isHistory = false,
    this.currencySymbol = 'Rs. ',
  });

  @override
  Widget build(BuildContext context) {
    final bool isBorrowed = type == 'borrowed';
    final Color typeColor = isBorrowed ? AppColors.error : AppColors.success;
    final Color displayColor = isHistory ? AppColors.systemGray : typeColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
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
                color: displayColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
              child: Icon(
                Icons.person_rounded,
                color: displayColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                personName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: AppTypography.subhead,
                  color: isHistory ? AppColors.secondaryLabel : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            isHistory
                ? Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.systemGray, size: 14),
                      const SizedBox(width: 4),
                      const Text(
                        'Fully Repaid',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: AppColors.secondaryLabel,
                          fontSize: AppTypography.footnote,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Text(
                    '$currencySymbol${totalOutstanding.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: AppTypography.subhead,
                      color: typeColor,
                      letterSpacing: -0.3,
                    ),
                  ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray4, size: 20),
          ],
        ),
      ),
    );
  }
}
