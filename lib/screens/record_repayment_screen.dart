import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../models/repayment.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class RecordRepaymentScreen extends StatefulWidget {
  final Loan loan;
  const RecordRepaymentScreen({super.key, required this.loan});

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
    // Pre-fill with the remaining outstanding amount
    _amountController = TextEditingController(
      text: _remaining.toStringAsFixed(2),
    );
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
        SnackBar(content: Text('Amount cannot exceed remaining Rs. ${_remaining.toStringAsFixed(2)}')),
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
          content: Text('Rs. ${amount.toStringAsFixed(2)} repayment recorded!'),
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
          'This will record Rs. ${_remaining.toStringAsFixed(2)} as the final repayment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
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
            content: Text('${widget.loan.name} marked as fully repaid! ✓'),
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
          Text(label, style: TextStyle(color: Colors.grey.shade300, fontSize: 14)),
          Text(
            'Rs. ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              color: color ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.loan.amount > 0
        ? (widget.loan.paidAmount / widget.loan.amount).clamp(0.0, 1.0)
        : 0.0;
    final percentage = (progress * 100).toStringAsFixed(0);
    final typeColor = _isBorrowed ? AppColors.error : AppColors.success;
    final typeLabel = _isBorrowed ? 'Borrowed from' : 'Lent to';
    final returnLabel = _isBorrowed ? 'Repaid' : 'Returned';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isBorrowed ? 'Repay Borrowed Money' : 'Record Return'),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Loan Summary Card ──
            Container(
              color: typeColor,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.loan.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$typeLabel • ${DateFormat.yMMMd().format(widget.loan.date)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  _buildAmountRow('Original Amount', widget.loan.amount),
                  _buildAmountRow(returnLabel, widget.loan.paidAmount),
                  _buildAmountRow(
                    'Remaining',
                    _remaining,
                    color: Colors.white,
                    bold: true,
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$percentage% ${_isBorrowed ? "repaid" : "returned"}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            // ── Form ──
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
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Amount field
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: '${_isBorrowed ? "Repayment" : "Return"} Amount',
                          prefixText: 'Rs. ',
                          border: const OutlineInputBorder(),
                          helperText: 'Remaining: Rs. ${_remaining.toStringAsFixed(2)}',
                          helperStyle: TextStyle(color: typeColor),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Enter an amount';
                          final val = double.tryParse(v);
                          if (val == null || val <= 0) return 'Enter a valid amount';
                          if (val > _remaining) return 'Cannot exceed remaining Rs. ${_remaining.toStringAsFixed(2)}';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Date picker
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(DateFormat.yMMMd().format(_selectedDate)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Note field
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Note (Optional)',
                          border: OutlineInputBorder(),
                          hintText: 'e.g. Partial payment via UPI',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Primary button
                      ElevatedButton.icon(
                        onPressed: _recordRepayment,
                        icon: const Icon(Icons.check),
                        label: Text(
                          'Record ${_isBorrowed ? "Repayment" : "Return"}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: typeColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Mark fully repaid button
                      OutlinedButton.icon(
                        onPressed: _markFullyRepaid,
                        icon: const Icon(Icons.done_all),
                        label: const Text(
                          'Mark as Fully Repaid',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.success,
                          side: const BorderSide(color: AppColors.success),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],

                    // Repayment history
                    const Text(
                      'Repayment History',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Repayment>>(
                      future: Provider.of<LoanProvider>(context, listen: false)
                          .getRepaymentsForLoan(widget.loan.id!),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final repayments = snapshot.data ?? [];
                        if (repayments.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'No repayments recorded yet.',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Column(
                          children: repayments
                              .map((r) => _RepaymentHistoryItem(
                                    repayment: r,
                                    isBorrowed: _isBorrowed,
                                  ))
                              .toList(),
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
}

class _RepaymentHistoryItem extends StatelessWidget {
  final Repayment repayment;
  final bool isBorrowed;
  const _RepaymentHistoryItem({required this.repayment, required this.isBorrowed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.success.withOpacity(0.1),
            child: const Icon(Icons.check, color: AppColors.success, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repayment.note ?? (isBorrowed ? 'Repayment' : 'Return'),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  DateFormat.yMMMd().format(repayment.date),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '+ Rs. ${repayment.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
