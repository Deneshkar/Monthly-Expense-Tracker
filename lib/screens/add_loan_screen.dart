import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';

class AddLoanScreen extends StatefulWidget {
  final String? defaultType;
  final String? defaultName;
  final String? lockedPersonName;
  final String? lockedPersonType;
  final Loan? existingLoan;

  const AddLoanScreen({
    super.key,
    this.defaultType,
    this.defaultName,
    this.lockedPersonName,
    this.lockedPersonType,
    this.existingLoan,
  });

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  late String _type;
  bool _isSaving = false;

  bool get _isLockedToPerson => widget.lockedPersonName != null;
  bool get _isEditing => widget.existingLoan != null;

  @override
  void initState() {
    super.initState();

    if (_isLockedToPerson) {
      _nameController.text = widget.lockedPersonName!;
      _type = widget.lockedPersonType ?? 'lent';
    } else {
      _type = widget.defaultType ?? 'borrowed';
      if (widget.defaultName != null) {
        _nameController.text = widget.defaultName!;
      }
    }

    if (_isEditing) {
      final loan = widget.existingLoan!;
      _nameController.text = loan.name;
      _amountController.text = loan.amount.toString();
      _reasonController.text = loan.reason ?? '';
      _selectedDate = loan.date;
      _type = loan.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _presentDatePicker() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 5, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: firstDate,
      lastDate: now,
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _saveTransaction() async {
    if (_isSaving) return;
    if (_formKey.currentState!.validate()) {
      final enteredAmount = double.tryParse(_amountController.text);

      if (enteredAmount == null || enteredAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid positive amount.')),
        );
        return;
      }

      setState(() => _isSaving = true);

      final loanData = Loan(
        id: widget.existingLoan?.id,
        userId: widget.existingLoan?.userId,
        name: _nameController.text.trim(),
        amount: enteredAmount,
        paidAmount: widget.existingLoan?.paidAmount ?? 0.0,
        date: _selectedDate,
        reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
        type: _type,
        isRepaid: widget.existingLoan?.isRepaid ?? false,
      );

      final provider = Provider.of<LoanProvider>(context, listen: false);
      if (_isEditing) {
        await provider.updateLoan(loanData);
      } else {
        await provider.addLoan(loanData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Transaction updated!' : 'Transaction saved!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String appBarTitle;
    if (_isEditing) {
      appBarTitle = 'Edit Transaction';
    } else if (_isLockedToPerson) {
      appBarTitle = 'Add Transaction';
    } else {
      appBarTitle = 'Add Transaction';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveTransaction,
            child: _isSaving
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                : const Text(
                    'Save',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: AppTypography.body,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Type toggle
                  if (_isLockedToPerson || _isEditing) ...[
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: (_type == 'borrowed' ? AppColors.error : AppColors.success).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _type == 'borrowed' ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                              size: 18,
                              color: _type == 'borrowed' ? AppColors.error : AppColors.success,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _type == 'borrowed' ? 'I Borrowed Money' : 'I Lent Money',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: AppTypography.subhead,
                                fontWeight: FontWeight.w600,
                                color: _type == 'borrowed' ? AppColors.error : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ] else ...[
                    // iOS-style segmented control
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray6,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _type = 'borrowed'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _type == 'borrowed' ? Theme.of(context).colorScheme.surface : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppRadius.small - 1),
                                  boxShadow: _type == 'borrowed'
                                      ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 1))]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_downward_rounded, size: 16, color: _type == 'borrowed' ? AppColors.error : AppColors.secondaryLabel),
                                    const SizedBox(width: 6),
                                    Text(
                                      'I Borrowed',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: AppTypography.footnote,
                                        fontWeight: _type == 'borrowed' ? FontWeight.w600 : FontWeight.w500,
                                        color: _type == 'borrowed' ? Theme.of(context).colorScheme.onSurface : AppColors.secondaryLabel,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _type = 'lent'),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: _type == 'lent' ? Theme.of(context).colorScheme.surface : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppRadius.small - 1),
                                  boxShadow: _type == 'lent'
                                      ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 1))]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.arrow_upward_rounded, size: 16, color: _type == 'lent' ? AppColors.success : AppColors.secondaryLabel),
                                    const SizedBox(width: 6),
                                    Text(
                                      'I Lent',
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontFamily,
                                        fontSize: AppTypography.footnote,
                                        fontWeight: _type == 'lent' ? FontWeight.w600 : FontWeight.w500,
                                        color: _type == 'lent' ? Theme.of(context).colorScheme.onSurface : AppColors.secondaryLabel,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Name Field
                  _buildSectionHeader('Name'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _nameController,
                      readOnly: _isLockedToPerson,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: AppTypography.body,
                        color: _isLockedToPerson ? AppColors.secondaryLabel : Theme.of(context).colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter name',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.systemGray, size: 20),
                        suffixIcon: _isLockedToPerson
                            ? const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.systemGray)
                            : null,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a name.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Amount Field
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
                      autofocus: !_isEditing,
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
                            getCurrencySymbol(Provider.of<SettingsProvider>(context).currency),
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: AppTypography.body,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondaryLabel,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an amount.';
                        }
                        final parsedValue = double.tryParse(value);
                        if (parsedValue == null || parsedValue <= 0) {
                          return 'Please enter a valid number greater than 0.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Reason Field
                  _buildSectionHeader('Reason (Optional)'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      border: Border.all(color: Theme.of(context).dividerTheme.color ?? AppColors.systemGray5, width: 0.5),
                    ),
                    child: TextFormField(
                      controller: _reasonController,
                      style: const TextStyle(fontFamily: AppTypography.fontFamily, fontSize: AppTypography.body),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Lunch, Rent, Trip...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        prefixIcon: Icon(Icons.notes_rounded, color: AppColors.systemGray, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Date Section
                  _buildSectionHeader('Date'),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: _presentDatePicker,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Date',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: AppTypography.footnote,
                                    color: AppColors.secondaryLabel,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.fontFamily,
                                    fontSize: AppTypography.body,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: AppColors.systemGray3, size: 22),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),

                  // Save Button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveTransaction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(
                              _isEditing ? 'Update Transaction' : 'Save Transaction',
                              style: const TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: AppTypography.body,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
