import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/activity_item.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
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
    // delay calculation so providers can be accessed in initState without listen: false issues if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateBalances();
    });
  }

  void _calculateBalances() {
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
    final loanProvider = Provider.of<LoanProvider>(context, listen: false);

    double balance = 0.0;
    
    for (var exp in expenseProvider.expenses) {
      if (exp.date.isBefore(widget.item.date) || exp.date.isAtSameMomentAs(widget.item.date) && exp.id != widget.item.id) {
        if (exp.isIncome) {
          balance += exp.amount;
        } else {
          balance -= exp.amount;
        }
      }
    }

    for (var loan in loanProvider.loans) {
      if (loan.date.isBefore(widget.item.date) || loan.date.isAtSameMomentAs(widget.item.date) && loan.id != widget.item.id) {
        if (loan.type == 'lent') {
          balance -= loan.amount;
        } else if (loan.type == 'borrowed') {
          balance += loan.amount;
        }
      }
    }

    for (var rep in loanProvider.allRepayments) {
      if (rep.date.isBefore(widget.item.date) || rep.date.isAtSameMomentAs(widget.item.date) && rep.id != widget.item.id) {
        try {
          final loan = loanProvider.loans.firstWhere((l) => l.id == rep.loanId);
          if (loan.type == 'lent') {
            balance += rep.amount; 
          } else if (loan.type == 'borrowed') {
            balance -= rep.amount; 
          }
        } catch (e) {
          // loan not found
        }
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
        iconColor = Colors.orange;
        prefix = '+ '; // wait, borrowed money increases balance
        break;
      case ActivityType.lent:
        iconColor = AppColors.primary;
        prefix = '- '; // lent money decreases balance
        break;
      case ActivityType.repayment:
        bool isRepaidTo = widget.item.title.startsWith('Repaid to');
        iconColor = isRepaidTo ? AppColors.error : AppColors.success;
        prefix = isRepaidTo ? '- ' : '+ ';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
      ),
      body: _isCalculating
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: iconColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(widget.item.icon, color: iconColor, size: 32),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.item.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$prefix${widget.item.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: iconColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          DateFormat('MMM d, yyyy · jm').format(widget.item.date),
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Balance before', style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '${widget.currencySymbol}${_balanceBefore.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Balance after', style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '${widget.currencySymbol}${_balanceAfter.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
