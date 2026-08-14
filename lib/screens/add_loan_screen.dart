import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class AddLoanScreen extends StatefulWidget {
  final String? defaultType;
  final String? defaultName;
  /// When set, the form is locked to this person (name not editable, type not toggleable).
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
  late String _type; // 'borrowed' or 'lent'

  bool get _isLockedToPerson => widget.lockedPersonName != null;
  bool get _isEditing => widget.existingLoan != null;

  @override
  void initState() {
    super.initState();

    // Locked-to-person mode (from PersonDetailsScreen)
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
    if (_formKey.currentState!.validate()) {
      final enteredAmount = double.tryParse(_amountController.text);

      if (enteredAmount == null || enteredAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid positive amount.')),
        );
        return;
      }

      final loanData = Loan(
        id: widget.existingLoan?.id,
        userId: widget.existingLoan?.userId,
        name: _nameController.text.trim(),
        amount: enteredAmount,
        paidAmount: widget.existingLoan?.paidAmount ?? 0.0,
        date: _selectedDate,
        reason: _reasonController.text.trim().isEmpty
            ? null
            : _reasonController.text.trim(),
        type: _type,
        isRepaid: widget.existingLoan?.isRepaid ?? false,
      );

      final provider = Provider.of<LoanProvider>(context, listen: false);
      final navigator = Navigator.of(context);
      if (_isEditing) {
        await provider.updateLoan(loanData);
      } else {
        await provider.addLoan(loanData);
      }

      navigator.pop();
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
      appBar: AppBar(
        title: Text(appBarTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Type display ──
                      // If locked to person: show chip (no toggle)
                      // If editing: show chip (no toggle)
                      // If global add: show segmented button
                      if (_isLockedToPerson || _isEditing) ...[
                        Center(
                          child: Chip(
                            label: Text(_type == 'borrowed' ? 'I Borrowed Money' : 'I Lent Money'),
                            avatar: Icon(
                              _type == 'borrowed' ? Icons.arrow_downward : Icons.arrow_upward,
                              size: 16,
                            ),
                            backgroundColor: (_type == 'borrowed' ? AppColors.error : AppColors.success).withOpacity(0.12),
                            labelStyle: TextStyle(
                              color: _type == 'borrowed' ? AppColors.error : AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                            side: BorderSide.none,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        Center(
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'borrowed',
                                label: Text('I Borrowed'),
                                icon: Icon(Icons.arrow_downward),
                              ),
                              ButtonSegment(
                                value: 'lent',
                                label: Text('I Lent'),
                                icon: Icon(Icons.arrow_upward),
                              ),
                            ],
                            selected: {_type},
                            onSelectionChanged: (Set<String> newSelection) {
                              setState(() {
                                _type = newSelection.first;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // ── Name Field ──
                      // Read-only if locked to person
                      TextFormField(
                        controller: _nameController,
                        readOnly: _isLockedToPerson,
                        decoration: InputDecoration(
                          labelText: 'Name',
                          filled: true,
                          fillColor: _isLockedToPerson
                              ? (Theme.of(context).brightness == Brightness.light
                                  ? Colors.grey.shade100
                                  : Colors.black26)
                              : (Theme.of(context).brightness == Brightness.light
                                  ? Colors.grey.shade50
                                  : Colors.black12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          suffixIcon: _isLockedToPerson
                              ? const Icon(Icons.lock_outline, size: 16, color: Colors.grey)
                              : null,
                        ),
                        style: _isLockedToPerson
                            ? TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)
                            : null,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ── Amount Field ──
                      TextFormField(
                        controller: _amountController,
                        autofocus: !_isEditing,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Amount',
                          prefixText: 'Rs. ',
                          filled: true,
                          fillColor: Theme.of(context).brightness == Brightness.light
                              ? Colors.grey.shade50
                              : Colors.black12,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                      const SizedBox(height: 16),

                      // ── Reason Field (Optional) ──
                      TextFormField(
                        controller: _reasonController,
                        decoration: InputDecoration(
                          labelText: 'Reason (Optional)',
                          hintText: 'e.g. Lunch, Rent, Trip...',
                          filled: true,
                          fillColor: Theme.of(context).brightness == Brightness.light
                              ? Colors.grey.shade50
                              : Colors.black12,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Date Picker ──
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.light
                              ? Colors.grey.shade50
                              : Colors.black12,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Date',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat('MMMM d, yyyy').format(_selectedDate),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _presentDatePicker,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Change', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // ── Save Button ──
                      ElevatedButton(
                        onPressed: _saveTransaction,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          _isEditing ? 'Update Transaction' : 'Save Transaction',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
