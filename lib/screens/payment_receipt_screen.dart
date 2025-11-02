import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/payment.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';

class PaymentReceiptScreen extends StatelessWidget {
  final Payment payment;

  const PaymentReceiptScreen({
    super.key,
    required this.payment,
  });

  List<Transaction> _getPaymentTransactions() {
    return payment.transactionIds
        .map((id) => DatabaseService.getTransaction(id))
        .where((t) => t != null)
        .cast<Transaction>()
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _getPaymentTransactions();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Text('🧾'),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.paymentReceipt),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppConstants.paddingLarge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(AppEmojis.creditCard),
                          SizedBox(width: AppConstants.paddingSmall),
                          Text(
                            'Credit Card',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeLarge,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppConstants.paddingSmall),
                      Text(
                        '${AppStrings.cutoff}: ${payment.cutoffPeriod}',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeMedium,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      Divider(height: AppConstants.paddingLarge),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              '${AppEmojis.money} ${AppStrings.totalToPayLabel}',
                              style: TextStyle(
                                fontSize: AppConstants.fontSizeMedium,
                                color: AppConstants.textSecondary,
                              ),
                            ),
                            SizedBox(height: AppConstants.paddingSmall),
                            Text(
                              '${AppConstants.currencySymbol}${payment.totalAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: AppConstants.fontSizeXXLarge + 8,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: AppConstants.paddingLarge),
                      _buildInfoRow(
                        '${AppStrings.paidOn}:',
                        DateFormat(AppConstants.dateFormat).format(payment.paidDate),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: AppConstants.paddingLarge),

              // Transactions List
              Text(
                '${AppEmojis.list} ${AppStrings.transactionsPaid} (${transactions.length})',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeLarge,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: AppConstants.paddingMedium),

              ...transactions.map((transaction) {
                return _buildTransactionCard(transaction);
              }).toList(),

              SizedBox(height: AppConstants.paddingLarge),

              // Breakdown Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppConstants.paddingLarge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(AppEmojis.chart),
                          SizedBox(width: AppConstants.paddingSmall),
                          Text(
                            AppStrings.breakdown,
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeLarge,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppConstants.paddingMedium),
                      _buildInfoRow(
                        '• ${AppStrings.postedItems}:',
                        '${AppConstants.currencySymbol}${payment.postedAmount.toStringAsFixed(2)}',
                      ),
                      SizedBox(height: AppConstants.paddingSmall),
                      _buildInfoRow(
                        '• ${AppStrings.unpostedItems}:',
                        '${AppConstants.currencySymbol}${payment.unpostedAmount.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: AppConstants.paddingXLarge),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Export feature coming soon!')),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.all(AppConstants.paddingMedium),
                        side: BorderSide(color: AppConstants.primaryColor),
                      ),
                      child: Text(AppStrings.share),
                    ),
                  ),
                  SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.all(AppConstants.paddingMedium),
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(AppStrings.close),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            color: AppConstants.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(Transaction transaction) {
    return Card(
      margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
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
                Text(
                  '${DateFormat(AppConstants.dateFormatShort).format(transaction.date)} • ${transaction.merchant}',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AppConstants.currencySymbol}${transaction.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingSmall,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: transaction.status == TransactionStatus.posted
                        ? AppConstants.postedColor.withOpacity(0.1)
                        : AppConstants.unpostedColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Text(
                    transaction.status.displayName,
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeSmall,
                      color: transaction.status == TransactionStatus.posted
                          ? AppConstants.postedColor
                          : AppConstants.unpostedColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}