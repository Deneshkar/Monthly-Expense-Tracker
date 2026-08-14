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
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            // Colored top bar
            Container(height: 4, color: isHistory ? Colors.grey : typeColor),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: (isHistory ? Colors.grey : typeColor).withOpacity(0.12),
                    child: Icon(
                      Icons.person,
                      color: isHistory ? Colors.grey : typeColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          personName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isHistory ? Colors.grey.shade700 : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (isHistory)
                          Row(
                            children: [
                              Icon(Icons.check_circle, color: AppColors.success, size: 14),
                              const SizedBox(width: 4),
                              const Text(
                                'Fully Repaid',
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            'Outstanding: Rs. ${totalOutstanding.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: typeColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
