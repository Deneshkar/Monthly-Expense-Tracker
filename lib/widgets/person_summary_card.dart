import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PersonSummaryCard extends StatelessWidget {
  final String personName;
  final double totalOutstanding;
  final String type; // 'borrowed' or 'lent'
  final VoidCallback onTap;
  final bool isHistory;

  const PersonSummaryCard({
    super.key,
    required this.personName,
    required this.totalOutstanding,
    required this.type,
    required this.onTap,
    this.isHistory = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBorrowed = type == 'borrowed';
    final Color typeColor = isBorrowed ? AppColors.error : AppColors.success;
    final Color displayColor = isHistory ? Colors.grey : typeColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Tinted Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: displayColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.person,
                    color: displayColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Name
                Expanded(
                  child: Text(
                    personName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isHistory ? Colors.grey.shade600 : null,
                    ),
                  ),
                ),
                
                // Amount Pill or Fully Repaid Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isHistory ? Colors.grey.withOpacity(0.1) : typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: isHistory 
                    ? Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.grey, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Fully Repaid',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'Rs. ${totalOutstanding.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: typeColor,
                        ),
                      ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
