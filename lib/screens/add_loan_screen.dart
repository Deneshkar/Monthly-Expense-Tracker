import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../utils/constants.dart';

class AddLoanScreen extends StatefulWidget {
  final String? defaultType;
  final Loan? existingLoan;
  const AddLoanScreen({super.key, this.defaultType, this.existingLoan});

  @override
  State<AddLoanScreen> createState() => _AddLoanScreenState();
}

class _AddLoanScreenState extends State<AddLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _paidAmountController = TextEditingController();
  final _reasonController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  late String _type; // 'borrowed' or 'lent'

  @override
  void initState() {
    super.initState();
    _type = widget.defaultType ?? 'borrowed';
    
    if (widget.existingLoan != null) {
      final loan = widget.existingLoan!;
      _nameController.text = loan.name;
      _amountController.text = loan.amount.toString();
      _paidAmountController.text = loan.paidAmount > 0 ? loan.paidAmount.toString() : '';
      _reasonController.text = loan.reason ?? '';
      _selectedDate = loan.date;
      _type = loan.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _paidAmountController.dispose();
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

  void _saveLoan() {
    if (_formKey.currentState!.validate()) {
      final enteredAmount = double.tryParse(_amountController.text);
      final enteredPaidAmount = double.tryParse(_paidAmountController.text) ?? 0.0;
      
      if (enteredAmount == null || enteredAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid positive amount.')),
        );
        return;
      }
      
      if (enteredPaidAmount < 0 || enteredPaidAmount > enteredAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Paid amount must be between 0 and total amount.')),
        );
        return;
      }

      final loanData = Loan(
        id: widget.existingLoan?.id,
        userId: widget.existingLoan?.userId,
        name: _nameController.text.trim(),
        amount: enteredAmount,
        paidAmount: enteredPaidAmount,
        date: _selectedDate,
        reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
        type: _type,
        isRepaid: widget.existingLoan?.isRepaid ?? false,
      );

      final provider = Provider.of<LoanProvider>(context, listen: false);
      if (widget.existingLoan != null) {
        provider.updateLoan(loanData);
      } else {
        provider.addLoan(loanData);
      }
      
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingLoan != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Loan/Debt' : 'Add Loan/Debt'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Type Toggle (only when adding a new record)
                      if (!isEditing) ...[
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
                      ] else ...[
                        Center(
                          child: Chip(
                            label: Text(_type == 'borrowed' ? 'Borrowed Money' : 'Lent Money'),
                            avatar: Icon(_type == 'borrowed' ? Icons.arrow_downward : Icons.arrow_upward, size: 16),
                            backgroundColor: (_type == 'borrowed' ? AppColors.error : AppColors.success).withOpacity(0.1),
                            labelStyle: TextStyle(
                              color: _type == 'borrowed' ? AppColors.error : AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                            side: BorderSide.none,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Amount Field
                      TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Total Amount',
                          prefixText: 'Rs. ',
                          border: OutlineInputBorder(),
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
                      
                      // Paid Amount Field
                      TextFormField(
                        controller: _paidAmountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Paid/Returned Amount (Optional)',
                          prefixText: 'Rs. ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Reason Field (Optional)
                      TextFormField(
                        controller: _reasonController,
                        decoration: const InputDecoration(
                          labelText: 'Reason (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Date Picker
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Date: ${DateFormat.yMd().format(_selectedDate)}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _presentDatePicker,
                            icon: const Icon(Icons.calendar_month),
                            label: const Text('Choose Date'),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Save Button
                      ElevatedButton(
                        onPressed: _saveLoan,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          isEditing ? 'Update Record' : 'Save Record',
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
