import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/activity_item.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class TransactionDetailsScreen extends StatefulWidget {
  final ActivityItem item;
  final String currencySymbol;

  const TransactionDetailsScreen({
    super.key,
    required this.item,
    required this.currencySymbol,
  });

  @override
  State<TransactionDetailsScreen> createState() => _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  double _balanceBefore = 0;
  double _balanceAfter = 0;
  bool _isCalculating = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateBalances();
    });
  }

  void _calculateBalances() {
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
    final loanProvider = Provider.of<LoanProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);

    double balance = settingsProvider.balanceOffset;

    for (var exp in expenseProvider.expenses) {
      if ((exp.date.isBefore(widget.item.date) || exp.date.isAtSameMomentAs(widget.item.date)) && exp.id != widget.item.id) {
        if (exp.isIncome) {
          balance += exp.amount;
        } else {
          balance -= exp.amount;
        }
      }
    }

    for (var loan in loanProvider.loans) {
      if ((loan.date.isBefore(widget.item.date) || loan.date.isAtSameMomentAs(widget.item.date)) && loan.id != widget.item.id) {
        if (loan.type == 'lent') {
          balance -= loan.amount;
        } else if (loan.type == 'borrowed') {
          balance += loan.amount;
        }
      }
    }

    for (var rep in loanProvider.allRepayments) {
      if ((rep.date.isBefore(widget.item.date) || rep.date.isAtSameMomentAs(widget.item.date)) && rep.id != widget.item.id) {
        try {
          final loan = loanProvider.loans.firstWhere((l) => l.id == rep.loanId);
          if (loan.type == 'lent') {
            balance += rep.amount;
          } else if (loan.type == 'borrowed') {
            balance -= rep.amount;
          }
        } catch (e) {}
      }
    }

    _balanceBefore = balance;

    double delta = 0;
    switch (widget.item.type) {
      case ActivityType.expense:
        delta = -widget.item.amount;
        break;
      case ActivityType.income:
        delta = widget.item.amount;
        break;
      case ActivityType.lent:
        delta = -widget.item.amount;
        break;
      case ActivityType.borrowed:
        delta = widget.item.amount;
        break;
      case ActivityType.repayment:
        if (widget.item.title.startsWith('Repaid by')) {
          delta = widget.item.amount;
        } else {
          delta = -widget.item.amount;
        }
        break;
    }

    _balanceAfter = _balanceBefore + delta;

    if (mounted) {
      setState(() {
        _isCalculating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Color iconColor;
    String prefix = '';

    switch (widget.item.type) {
      case ActivityType.expense:
        iconColor = AppColors.error;
        prefix = '- ';
        break;
      case ActivityType.income:
        iconColor = AppColors.success;
        prefix = '+ ';
        break;
      case ActivityType.borrowed:
        iconColor = AppColors.systemOrange;
        prefix = '+ ';
        break;
      case ActivityType.lent:
        iconColor = AppColors.primary;
        prefix = '- ';
        break;
      case ActivityType.repayment:
        bool isRepaidTo = widget.item.title.startsWith('Repaid to');
        iconColor = isRepaidTo ? AppColors.error : AppColors.success;
        prefix = isRepaidTo ? '- ' : '+ ';
        break;
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Transaction Details'),
      ),
      body: _isCalculating
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Transaction Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: iconColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(widget.item.icon, color: iconColor, size: 30),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.item.title,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: AppTypography.title3,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$prefix${widget.currencySymbol}${widget.item.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: iconColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('EEEE, MMM d, yyyy · jm').format(widget.item.date),
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: AppTypography.footnote,
                            color: AppColors.secondaryLabel,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Balance Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.large),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          title: 'Net cashflow before this',
                          subtitle: 'Sum of all other transactions',
                          value: '${widget.currencySymbol}${_balanceBefore.toStringAsFixed(0)}',
                          valueColor: _balanceBefore >= 0 ? AppColors.success : AppColors.error,
                        ),
                        const Divider(height: 32),
                        _buildInfoRow(
                          title: 'Net cashflow after this',
                          subtitle: 'Includes this transaction',
                          value: '${widget.currencySymbol}${_balanceAfter.toStringAsFixed(0)}',
                          valueColor: _balanceAfter >= 0 ? AppColors.success : AppColors.error,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Info Note
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary.withOpacity(0.7)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Includes: income, expenses, loans lent/borrowed, and repayments',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.footnote,
                              color: AppColors.primary.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow({
    required String title,
    required String subtitle,
    required String value,
    required Color valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.subhead,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: AppTypography.caption1,
                  color: AppColors.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: AppTypography.subhead,
            fontWeight: FontWeight.w600,
            color: valueColor,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}
