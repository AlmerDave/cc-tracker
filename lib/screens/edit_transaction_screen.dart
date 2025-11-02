import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/transaction.dart';

class EditTransactionScreen extends StatefulWidget {
  final Transaction transaction;

  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _merchantController;
  late TextEditingController _amountController;
  late TextEditingController _installmentCurrentController;
  late TextEditingController _installmentTotalController;

  late DateTime _selectedDate;
  late TransactionType _selectedType;
  late TransactionStatus _selectedStatus;
  late bool _isInstallment;

  @override
  void initState() {
    super.initState();
    _merchantController = TextEditingController(text: widget.transaction.merchant);
    _amountController = TextEditingController(
      text: widget.transaction.amount.toStringAsFixed(2),
    );
    _installmentCurrentController = TextEditingController(
      text: widget.transaction.installmentCurrent?.toString() ?? '1',
    );
    _installmentTotalController = TextEditingController(
      text: widget.transaction.installmentTotal?.toString() ?? '12',
    );

    _selectedDate = widget.transaction.date;
    _selectedType = widget.transaction.type;
    _selectedStatus = widget.transaction.status;
    _isInstallment = widget.transaction.isInstallment;
  }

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

  void _save() {
    if (_formKey.currentState!.validate()) {
      final updatedTransaction = widget.transaction.copyWith(
        date: _selectedDate,
        merchant: _merchantController.text.trim(),
        amount: double.parse(_amountController.text),
        type: _selectedType,
        status: _selectedStatus,
        installmentCurrent: _isInstallment
            ? int.parse(_installmentCurrentController.text)
            : null,
        installmentTotal: _isInstallment
            ? int.parse(_installmentTotalController.text)
            : null,
      );

      Navigator.pop(context, updatedTransaction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Text('Edit Transaction'),
        actions: [
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(AppConstants.paddingMedium),
          children: [
            // Date Field
            _buildSectionLabel('📅 Date *'),
            InkWell(
              onTap: () => _selectDate(context),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              child: Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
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
                      style: TextStyle(fontSize: AppConstants.fontSizeLarge),
                    ),
                    Icon(Icons.calendar_today, color: AppConstants.primaryColor),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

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
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter merchant name';
                }
                return null;
              },
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Amount Field
            _buildSectionLabel('💵 Amount *'),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter amount';
                }
                if (double.tryParse(value) == null || double.parse(value) <= 0) {
                  return 'Please enter valid amount';
                }
                return null;
              },
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Type Field
            _buildSectionLabel('📌 Type *'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: TransactionType.values.map((type) {
                  return RadioListTile<TransactionType>(
                    title: Text(type.displayName),
                    value: type,
                    groupValue: _selectedType,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Status Field
            _buildSectionLabel('📊 Status *'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: TransactionStatus.values.map((status) {
                  return RadioListTile<TransactionStatus>(
                    title: Text(status.displayName),
                    value: status,
                    groupValue: _selectedStatus,
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value!;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: AppConstants.paddingMedium),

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

            // Installment Details
            if (_isInstallment) ...[
              SizedBox(height: AppConstants.paddingMedium),
              _buildSectionLabel('📊 Installment Details'),
              Container(
                padding: EdgeInsets.all(AppConstants.paddingMedium),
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
                                if (value == null || value.isEmpty) return 'Required';
                                final current = int.tryParse(value);
                                final total = int.tryParse(_installmentTotalController.text);
                                if (current == null || current <= 0) return 'Invalid';
                                if (total != null && current > total) return '> Total';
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
                                if (value == null || value.isEmpty) return 'Required';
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
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Save'),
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