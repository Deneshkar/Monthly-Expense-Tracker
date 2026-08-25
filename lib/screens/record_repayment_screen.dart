import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../models/repayment.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class RecordRepaymentScreen extends StatefulWidget {
  final Loan loan;
  final String currencySymbol;
  const RecordRepaymentScreen({super.key, required this.loan, this.currencySymbol = 'Rs. '});

  @override
  State<RecordRepaymentScreen> createState() => _RecordRepaymentScreenState();
}

class _RecordRepaymentScreenState extends State<RecordRepaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  double get _remaining => widget.loan.amount - widget.loan.paidAmount;
  bool get _isBorrowed => widget.loan.type == 'borrowed';

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: _remaining.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _recordRepayment() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount.')),
      );
      return;
    }
    if (amount > _remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Amount cannot exceed remaining ${widget.currencySymbol}${_remaining.toStringAsFixed(2)}')),
      );
      return;
    }

    final provider = Provider.of<LoanProvider>(context, listen: false);
    await provider.addRepayment(
      widget.loan,
      amount,
      _selectedDate,
      _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.currencySymbol}${amount.toStringAsFixed(2)} repayment recorded!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _markFullyRepaid() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Mark ${widget.loan.name} as Fully Repaid?'),
        content: Text(
          'This will record ${widget.currencySymbol}${_remaining.toStringAsFixed(2)} as the final repayment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.success),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final provider = Provider.of<LoanProvider>(context, listen: false);
      await provider.markFullyRepaid(widget.loan);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.loan.name} marked as fully repaid!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  Widget _buildAmountRow(String label, double amount, {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: Colors.white70,
              fontSize: AppTypography.footnote,
            ),
          ),
          Text(
            '${widget.currencySymbol}${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: AppTypography.footnote,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: color ?? Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.loan.amount > 0 ? (widget.loan.paidAmount / widget.loan.amount).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).toStringAsFixed(0);
    final typeColor = _isBorrowed ? AppColors.error : AppColors.success;
    final typeLabel = _isBorrowed ? 'Borrowed from' : 'Lent to';
    final returnLabel = _isBorrowed ? 'Repaid' : 'Returned';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isBorrowed ? 'Repay Borrowed Money' : 'Record Return'),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Summary Card
            Container(
              color: typeColor,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.loan.name,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white,
                      fontSize: AppTypography.title2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$typeLabel · ${DateFormat.yMMMd().format(widget.loan.date)}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white70,
                      fontSize: AppTypography.footnote,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildAmountRow('Original Amount', widget.loan.amount),
                  _buildAmountRow(returnLabel, widget.loan.paidAmount),
                  _buildAmountRow('Remaining', _remaining, color: Colors.white, bold: true),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$percentage% ${_isBorrowed ? "repaid" : "returned"}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white70,
                      fontSize: AppTypography.caption1,
                    ),
                  ),
                ],
              ),
            ),

            // Form
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_remaining > 0) ...[
                      Text(
                        'Record New ${_isBorrowed ? "Repayment" : "Return"}',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.title3,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Amount
                      _buildSectionHeader('Amount'),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                        ),
                        child: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(left: 16, right: 8),
                              child: Text(
                                widget.currencySymbol,
                                style: const TextStyle(
                                  fontFamily: AppTypography.fontFamily,
                                  fontSize: AppTypography.body,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondaryLabel,
                                ),
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                            helperText: 'Remaining: ${widget.currencySymbol}${_remaining.toStringAsFixed(2)}',
                            helperStyle: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              color: typeColor,
                              fontSize: AppTypography.caption1,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Enter an amount';
                            final val = double.tryParse(v);
                            if (val == null || val <= 0) return 'Enter a valid amount';
                            if (val > _remaining) return 'Cannot exceed remaining ${widget.currencySymbol}${_remaining.toStringAsFixed(2)}';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Date
                      _buildSectionHeader('Date'),
                      const SizedBox(height: AppSpacing.sm),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                            border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(AppRadius.small),
                                ),
                                child: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  DateFormat.yMMMd().format(_selectedDate),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: AppTypography.body,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray3, size: 22),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Note
                      _buildSectionHeader('Note (Optional)'),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                        ),
                        child: TextFormField(
                          controller: _noteController,
                          style: const TextStyle(fontFamily: AppTypography.fontFamily, fontSize: AppTypography.body),
                          decoration: const InputDecoration(
                            hintText: 'e.g. Partial payment via UPI',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: Icon(Icons.notes_rounded, color: AppColors.systemGray, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Record Button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _recordRepayment,
                          icon: const Icon(Icons.check_rounded, size: 20),
                          label: Text(
                            'Record ${_isBorrowed ? "Repayment" : "Return"}',
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: typeColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Mark fully repaid
                      SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _markFullyRepaid,
                          icon: const Icon(Icons.done_all_rounded, size: 20),
                          label: const Text(
                            'Mark as Fully Repaid',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.subhead,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.success,
                            side: const BorderSide(color: AppColors.success, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.medium)),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],

                    // Repayment history
                    const Text(
                      'Repayment History',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.title3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Repayment>>(
                      future: Provider.of<LoanProvider>(context, listen: false).getRepaymentsForLoan(widget.loan.id!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final repayments = snapshot.data ?? [];
                        if (repayments.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.medium),
                              border: Border.all(color: AppColors.systemGray5, width: 0.5),
                            ),
                            child: const Text(
                              'No repayments recorded yet.',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: AppTypography.subhead,
                                color: AppColors.secondaryLabel,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Column(
                          children: repayments.map((r) => _RepaymentHistoryItem(
                            repayment: r,
                            isBorrowed: _isBorrowed,
                            currencySymbol: widget.currencySymbol,
                          )).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontFamily: AppTypography.fontFamily,
        fontSize: AppTypography.caption1,
        fontWeight: FontWeight.w600,
        color: AppColors.secondaryLabel,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _RepaymentHistoryItem extends StatelessWidget {
  final Repayment repayment;
  final bool isBorrowed;
  final String currencySymbol;
  const _RepaymentHistoryItem({required this.repayment, required this.isBorrowed, this.currencySymbol = 'Rs. '});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: AppColors.systemGray5, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: const Icon(Icons.check_rounded, color: AppColors.success, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repayment.note ?? (isBorrowed ? 'Repayment' : 'Return'),
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: AppTypography.subhead,
                    color: AppColors.textLight,
                  ),
                ),
                Text(
                  DateFormat.yMMMd().format(repayment.date),
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.secondaryLabel,
                    fontSize: AppTypography.caption1,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+ $currencySymbol${repayment.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontFamily: AppTypography.fontFamily,
              color: AppColors.success,
              fontWeight: FontWeight.w700,
              fontSize: AppTypography.subhead,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}
