import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/widgets/loading_overlay.dart';
import 'package:cc_tracker/utils/snackbar_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  final _installmentCurrentController = TextEditingController(text: '1');
  final _installmentTotalController = TextEditingController(text: '12');

  DateTime _selectedDate = DateTime.now();
  TransactionType _selectedType = TransactionType.charge;
  TransactionStatus _selectedStatus = TransactionStatus.unposted;
  bool _isInstallment = false;

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _installmentCurrentController.dispose();
    _installmentTotalController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTransaction() async {
    if (_formKey.currentState!.validate()) {
      // Show loading
      LoadingOverlay.show(context, message: 'Saving transaction...');

      try {
        final transaction = Transaction(
          id: const Uuid().v4(),
          date: _selectedDate,
          merchant: _merchantController.text.trim(),
          amount: double.parse(_amountController.text),
          type: _selectedType,
          status: _selectedStatus,
          isPaid: false,
          installmentCurrent: _isInstallment
              ? int.parse(_installmentCurrentController.text)
              : null,
          installmentTotal: _isInstallment
              ? int.parse(_installmentTotalController.text)
              : null,
          createdAt: DateTime.now(),
        );

        await DatabaseService.addTransaction(transaction);

        // Hide loading
        if (mounted) {
          LoadingOverlay.hide(context);
          SnackbarHelper.showSuccess(context, 'Transaction added successfully!');
          Navigator.pop(context, true);
        }
      } catch (e) {
        // Hide loading
        if (mounted) {
          LoadingOverlay.hide(context);
          SnackbarHelper.showError(
            context,
            'Failed to save transaction: ${e.toString()}',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Text(AppEmojis.edit),
            SizedBox(width: AppConstants.paddingSmall),
            Text('Add Transaction'),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          children: [
            // Date Field
            _buildSectionLabel('📅 Date *'),
            InkWell(
              onTap: () => _selectDate(context),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              child: Container(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat(AppConstants.dateFormat).format(_selectedDate),
                      style: const TextStyle(fontSize: AppConstants.fontSizeLarge),
                    ),
                    const Icon(Icons.calendar_today, color: AppConstants.primaryColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Merchant Field
            _buildSectionLabel('🏪 Merchant *'),
            TextFormField(
              controller: _merchantController,
              decoration: InputDecoration(
                hintText: 'Enter merchant name...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter merchant name';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Amount Field
            _buildSectionLabel('💵 Amount *'),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                hintText: '0.00',
                prefixText: '${AppConstants.currencySymbol} ',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter amount';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter valid amount';
                }
                if (double.parse(value) <= 0) {
                  return 'Amount must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Type Field
            _buildSectionLabel('📌 Type *'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  RadioListTile<TransactionType>(
                    title: const Text('Charge'),
                    value: TransactionType.charge,
                    groupValue: _selectedType,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                  RadioListTile<TransactionType>(
                    title: const Text('Installment'),
                    value: TransactionType.installment,
                    groupValue: _selectedType,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                  RadioListTile<TransactionType>(
                    title: const Text('Payment'),
                    value: TransactionType.payment,
                    groupValue: _selectedType,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Status Field
            _buildSectionLabel('📊 Status *'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  RadioListTile<TransactionStatus>(
                    title: const Text('Posted'),
                    value: TransactionStatus.posted,
                    groupValue: _selectedStatus,
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                    },
                  ),
                  RadioListTile<TransactionStatus>(
                    title: const Text('Unposted'),
                    value: TransactionStatus.unposted,
                    groupValue: _selectedStatus,
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),

            // Installment Toggle
            _buildSectionLabel('🔄 Is this an installment?'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: SwitchListTile(
                title: Text(_isInstallment ? 'Yes' : 'No'),
                value: _isInstallment,
                onChanged: (value) {
                  setState(() {
                    _isInstallment = value;
                  });
                },
              ),
            ),

            // Installment Details (if enabled)
            if (_isInstallment) ...[
              const SizedBox(height: AppConstants.paddingMedium),
              _buildSectionLabel('📊 Installment Details'),
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _installmentCurrentController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Current',
                          border: OutlineInputBorder(),
                        ),
                        validator: _isInstallment
                            ? (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                final current = int.tryParse(value);
                                final total = int.tryParse(_installmentTotalController.text);
                                if (current == null || current <= 0) {
                                  return 'Invalid';
                                }
                                if (total != null && current > total) {
                                  return '> Total';
                                }
                                return null;
                              }
                            : null,
                      ),
                    ),
                    SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: TextFormField(
                        controller: _installmentTotalController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Total',
                          border: OutlineInputBorder(),
                        ),
                        validator: _isInstallment
                            ? (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                if (int.tryParse(value) == null || int.parse(value) <= 0) {
                                  return 'Invalid';
                                }
                                return null;
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: AppConstants.paddingXLarge),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      side: BorderSide(color: AppConstants.primaryColor),
                    ),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveTransaction,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Add'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppConstants.fontSizeMedium,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}