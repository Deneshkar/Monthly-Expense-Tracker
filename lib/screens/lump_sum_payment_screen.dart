import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class LumpSumPaymentScreen extends StatefulWidget {
  final String personName;
  final String type;
  final String currencySymbol;

  const LumpSumPaymentScreen({
    super.key,
    required this.personName,
    required this.type,
    this.currencySymbol = 'Rs. ',
  });

  @override
  State<LumpSumPaymentScreen> createState() => _LumpSumPaymentScreenState();
}

class _LumpSumPaymentScreenState extends State<LumpSumPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  bool get _isBorrowed => widget.type == 'borrowed';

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

  double get _totalOutstanding {
    return Provider.of<LoanProvider>(context, listen: false)
        .totalOutstandingFor(widget.personName, widget.type);
  }

  List<LoanAllocation> _computePreview() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return [];
    final provider = Provider.of<LoanProvider>(context, listen: false);
    return provider.computeFifoAllocation(
      personName: widget.personName,
      type: widget.type,
      amount: amount,
    );
  }

  void _confirmPayment() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount.')),
      );
      return;
    }

    final totalOutstanding = _totalOutstanding;
    final effectiveAmount = amount > totalOutstanding ? totalOutstanding : amount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_isBorrowed ? 'Confirm Debt Payment' : 'Confirm Receipt'),
        content: Text(
          'Apply ${widget.currencySymbol}${effectiveAmount.toStringAsFixed(2)} across active loans for ${widget.personName}?',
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

    if (confirmed != true || !context.mounted) return;

    final provider = Provider.of<LoanProvider>(context, listen: false);
    final allocations = await provider.applyLumpSumPayment(
      personName: widget.personName,
      type: widget.type,
      amount: effectiveAmount,
      date: _selectedDate,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    if (!context.mounted) return;

    final settledCount = allocations.where((a) => a.fullyRepaid).length;
    final message = settledCount > 0
        ? '${allocations.length} loans updated, $settledCount fully settled!'
        : '${allocations.length} loan(s) updated.';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _isBorrowed ? AppColors.error : AppColors.success;
    final totalOutstanding = _totalOutstanding;
    final preview = _computePreview();
    final enteredAmount = double.tryParse(_amountController.text) ?? 0;
    final isCapped = enteredAmount > totalOutstanding && totalOutstanding > 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isBorrowed ? 'Pay Debt' : 'Receive Payment'),
        backgroundColor: typeColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Summary Header
            Container(
              color: typeColor,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.personName,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white,
                      fontSize: AppTypography.title2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isBorrowed ? 'Total amount you owe' : 'Total outstanding balance',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      color: Colors.white70,
                      fontSize: AppTypography.footnote,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Outstanding',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white70,
                          fontSize: AppTypography.footnote,
                        ),
                      ),
                      Text(
                        '${widget.currencySymbol}${totalOutstanding.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: AppTypography.footnote,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Active Loans',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white70,
                          fontSize: AppTypography.footnote,
                        ),
                      ),
                      Text(
                        '${Provider.of<LoanProvider>(context, listen: false).activeLoanCountFor(widget.personName, widget.type)}',
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: AppTypography.footnote,
                        ),
                      ),
                    ],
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
                    // Amount
                    _buildSectionHeader('Amount'),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.medium),
                        border: Border.all(
                          color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5,
                          width: 0.5,
                        ),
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
                          helperText: 'Outstanding: ${widget.currencySymbol}${totalOutstanding.toStringAsFixed(2)}',
                          helperStyle: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: typeColor,
                            fontSize: AppTypography.caption1,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Enter an amount';
                          final val = double.tryParse(v);
                          if (val == null || val <= 0) return 'Enter a valid amount';
                          return null;
                        },
                      ),
                    ),
                    if (isCapped) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Amount capped to outstanding ${widget.currencySymbol}${totalOutstanding.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.caption1,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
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
                          border: Border.all(
                            color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5,
                            width: 0.5,
                          ),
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
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray3,
                              size: 22,
                            ),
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
                        border: Border.all(
                          color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5,
                          width: 0.5,
                        ),
                      ),
                      child: TextFormField(
                        controller: _noteController,
                        style: const TextStyle(fontFamily: AppTypography.fontFamily, fontSize: AppTypography.body),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Cash payment',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          prefixIcon: Icon(Icons.notes_rounded, color: AppColors.systemGray, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // FIFO Preview
                    if (preview.isNotEmpty) ...[
                      _buildSectionHeader('Allocation Preview (Oldest First)'),
                      const SizedBox(height: AppSpacing.sm),
                      ...preview.map((a) => _buildAllocationCard(a)),
                      const SizedBox(height: 8),
                      // Unallocated remainder
                      Builder(builder: (context) {
                        final effectiveAmount = enteredAmount > totalOutstanding ? totalOutstanding : enteredAmount;
                        final totalAllocated = preview.fold(0.0, (sum, a) => sum + a.allocated);
                        final unallocated = effectiveAmount - totalAllocated;
                        if (unallocated <= 0.005) return const SizedBox.shrink();
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                            border: Border.all(color: AppColors.warning.withOpacity(0.3), width: 0.5),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${widget.currencySymbol}${unallocated.toStringAsFixed(2)} unallocated (no more active loans)',
                                  style: const TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: AppTypography.caption1,
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Confirm Button
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: (preview.isNotEmpty) ? _confirmPayment : null,
                        icon: const Icon(Icons.check_rounded, size: 20),
                        label: Text(
                          _isBorrowed ? 'Confirm Payment' : 'Confirm Receipt',
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: AppTypography.body,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: typeColor,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: typeColor.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                          ),
                        ),
                      ),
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

  Widget _buildAllocationCard(LoanAllocation allocation) {
    final loan = allocation.loan;
    final typeColor = _isBorrowed ? AppColors.error : AppColors.success;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: (allocation.fullyRepaid ? AppColors.success : typeColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: Icon(
                  allocation.fullyRepaid ? Icons.check_circle_rounded : Icons.receipt_long_rounded,
                  color: allocation.fullyRepaid ? AppColors.success : typeColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat.yMMMd().format(loan.date),
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.footnote,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (loan.reason != null && loan.reason!.isNotEmpty)
                      Text(
                        loan.reason!,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          fontSize: AppTypography.caption2,
                          color: AppColors.secondaryLabel,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (allocation.fullyRepaid)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Settled',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.caption2,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Allocated',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.caption2,
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                  Text(
                    '${widget.currencySymbol}${allocation.allocated.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.subhead,
                      fontWeight: FontWeight.w700,
                      color: typeColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Loan Total',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.caption2,
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                  Text(
                    '${widget.currencySymbol}${loan.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.subhead,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Remaining',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.caption2,
                      color: AppColors.secondaryLabel,
                    ),
                  ),
                  Text(
                    '${widget.currencySymbol}${(loan.remaining - allocation.allocated).clamp(0, double.infinity).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.subhead,
                      fontWeight: FontWeight.w600,
                      color: allocation.fullyRepaid ? AppColors.success : Theme.of(context).colorScheme.onSurface,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
