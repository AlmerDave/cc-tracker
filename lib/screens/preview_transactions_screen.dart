import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/services/duplicate_service.dart';
import 'package:cc_tracker/screens/edit_transaction_screen.dart';

class PreviewTransactionsScreen extends StatefulWidget {
  final List<Transaction> uniqueTransactions;
  final List<Transaction> duplicateTransactions;

  const PreviewTransactionsScreen({
    super.key,
    required this.uniqueTransactions,
    required this.duplicateTransactions,
  });

  @override
  State<PreviewTransactionsScreen> createState() =>
      _PreviewTransactionsScreenState();
}

class _PreviewTransactionsScreenState extends State<PreviewTransactionsScreen> {
  late List<Transaction> _transactions;
  late List<Transaction> _duplicates;

  @override
  void initState() {
    super.initState();
    _transactions = List.from(widget.uniqueTransactions);
    _duplicates = List.from(widget.duplicateTransactions);
  }

  Future<void> _saveAll() async {
    try {
      for (var transaction in _transactions) {
        await DatabaseService.addTransaction(transaction);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Saved ${_transactions.length} transaction(s)!',
            ),
            backgroundColor: AppConstants.postedColor,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _editTransaction(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTransactionScreen(
          transaction: _transactions[index],
        ),
      ),
    );

    if (result != null && result is Transaction) {
      setState(() {
        _transactions[index] = result;
      });
    }
  }

  void _removeTransaction(int index) {
    setState(() {
      _transactions.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Text(AppEmojis.edit),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.reviewEdit),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _transactions.isEmpty ? null : _saveAll,
            child: Text(
              '${AppStrings.saveAll} (${_transactions.length})',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        children: [
          // Summary
          if (_transactions.isNotEmpty || _duplicates.isNotEmpty)
            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: AppConstants.postedColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Text(
                '✅ ${AppStrings.foundNew} ${_transactions.length}, ${_duplicates.length} ${AppStrings.duplicatesSkipped}',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeMedium,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.postedColor,
                ),
              ),
            ),
          SizedBox(height: AppConstants.paddingMedium),

          // New Transactions
          if (_transactions.isNotEmpty) ...[
            ..._transactions.asMap().entries.map((entry) {
              final index = entry.key;
              final transaction = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
                child: _buildTransactionCard(transaction, index),
              );
            }).toList(),
          ],

          // Duplicates Section
          if (_duplicates.isNotEmpty) ...[
            SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Text(AppEmojis.warning),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  '${AppStrings.duplicatesFound} (${_duplicates.length})',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.unpostedColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingSmall),
            ..._duplicates.map((duplicate) {
              return Padding(
                padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
                child: _buildDuplicateCard(duplicate),
              );
            }).toList(),
          ],

          // Empty State
          if (_transactions.isEmpty && _duplicates.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(AppConstants.paddingXLarge),
                child: Text(
                  'No transactions found in the image.\nPlease try again with a clearer image.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ),
            ),

          SizedBox(height: AppConstants.paddingXLarge),

          // Action Buttons
          if (_transactions.isNotEmpty)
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
                    onPressed: _saveAll,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('${AppStrings.saveAll} (${_transactions.length})'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Transaction transaction, int index) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('✅'),
                    SizedBox(width: AppConstants.paddingSmall),
                    Text(
                      'Transaction ${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (transaction.isInstallment) ...[
                      SizedBox(width: AppConstants.paddingSmall),
                      Text('🔄 INSTL'),
                    ],
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, size: AppConstants.iconSizeSmall),
                      onPressed: () => _editTransaction(index),
                      color: AppConstants.primaryColor,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                    SizedBox(width: AppConstants.paddingSmall),
                    IconButton(
                      icon: Icon(Icons.delete, size: AppConstants.iconSizeSmall),
                      onPressed: () => _removeTransaction(index),
                      color: AppConstants.errorColor,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
            Divider(height: AppConstants.paddingMedium),
            _buildInfoRow(
              '📅',
              DateFormat(AppConstants.dateFormat).format(transaction.date),
            ),
            _buildInfoRow('🏪', transaction.merchant),
            _buildInfoRow(
              '💵',
              '${AppConstants.currencySymbol} ${transaction.amount.toStringAsFixed(2)}',
            ),
            _buildInfoRow(
              '📌',
              '${transaction.type.displayName} • ${transaction.status.displayName}',
            ),
            if (transaction.isInstallment)
              _buildInfoRow(
                '📊',
                'Progress: ${transaction.installmentCurrent} of ${transaction.installmentTotal} months',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDuplicateCard(Transaction duplicate) {
    final original = DuplicateService.getOriginalTransaction(duplicate);
    
    return Card(
      elevation: 1,
      color: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        side: BorderSide(color: AppConstants.unpostedColor.withOpacity(0.3)),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('⊘'),
                SizedBox(width: AppConstants.paddingSmall),
                Expanded(
                  child: Text(
                    '${duplicate.merchant} - ${AppConstants.currencySymbol}${duplicate.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Text(
              '${AppStrings.alreadyExists} (${original != null ? DateFormat(AppConstants.dateFormatShort).format(original.date) : 'Unknown'})',
              style: TextStyle(
                fontSize: AppConstants.fontSizeSmall,
                color: AppConstants.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Row(
        children: [
          Text(icon),
          SizedBox(width: AppConstants.paddingSmall),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: AppConstants.fontSizeMedium),
            ),
          ),
        ],
      ),
    );
  }
}