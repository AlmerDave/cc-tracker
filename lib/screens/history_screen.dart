import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/payment.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/screens/payment_receipt_screen.dart';
import 'package:cc_tracker/widgets/empty_state.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Payment> _payments = [];

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  void _loadPayments() {
    setState(() {
      _payments = DatabaseService.getAllPayments();
    });
  }

  Map<String, List<Payment>> _groupPaymentsByMonth() {
    final Map<String, List<Payment>> grouped = {};
    
    for (var payment in _payments) {
      final monthYear = DateFormat('MMMM yyyy').format(payment.cutoffStart);
      if (!grouped.containsKey(monthYear)) {
        grouped[monthYear] = [];
      }
      grouped[monthYear]!.add(payment);
    }
    
    return grouped;
  }

  double _getTotalPaidLastThreeMonths() {
    if (_payments.isEmpty) return 0.0;
    
    final now = DateTime.now();
    final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);
    
    return _payments.where((p) {
      return p.paidDate.isAfter(threeMonthsAgo);
    }).fold(0.0, (sum, payment) => sum + payment.totalAmount);
  }

  int _getTransactionCountLastThreeMonths() {
    if (_payments.isEmpty) return 0;
    
    final now = DateTime.now();
    final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);
    
    return _payments.where((p) {
      return p.paidDate.isAfter(threeMonthsAgo);
    }).fold(0, (sum, payment) => sum + payment.transactionCount);
  }

  double _getAveragePerCutoff() {
    if (_payments.isEmpty) return 0.0;
    
    final now = DateTime.now();
    final threeMonthsAgo = DateTime(now.year, now.month - 3, now.day);
    
    final recentPayments = _payments.where((p) {
      return p.paidDate.isAfter(threeMonthsAgo);
    }).toList();
    
    if (recentPayments.isEmpty) return 0.0;
    
    final total = recentPayments.fold(0.0, (sum, payment) => sum + payment.totalAmount);
    return total / recentPayments.length;
  }

  @override
  Widget build(BuildContext context) {
    final groupedPayments = _groupPaymentsByMonth();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Text(AppEmojis.chart),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.paymentHistory),
          ],
        ),
      ),
      body: _payments.isEmpty ? _buildEmptyState() : _buildHistoryList(groupedPayments),
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.history,
      title: AppStrings.noPayments,
      message: AppStrings.makeFirstPayment,
    );
  }

  Widget _buildHistoryList(Map<String, List<Payment>> groupedPayments) {
    return ListView(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      children: [
        // Summary Card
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
                      '${AppStrings.summary} (${AppStrings.lastMonths})',
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeLarge,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppConstants.paddingMedium),
                _buildSummaryRow(
                  AppStrings.totalPaid,
                  '${AppConstants.currencySymbol}${_getTotalPaidLastThreeMonths().toStringAsFixed(2)}',
                ),
                Divider(height: AppConstants.paddingLarge),
                _buildSummaryRow(
                  AppStrings.totalTransactionsHistory,
                  _getTransactionCountLastThreeMonths().toString(),
                ),
                Divider(height: AppConstants.paddingLarge),
                _buildSummaryRow(
                  AppStrings.averagePerCutoff,
                  '${AppConstants.currencySymbol}${_getAveragePerCutoff().toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppConstants.paddingLarge),

        // Grouped Payments
        ...groupedPayments.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                child: Text(
                  '─── ${entry.key} ───',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textSecondary,
                  ),
                ),
              ),
              ...entry.value.map((payment) {
                return _buildPaymentCard(payment);
              }).toList(),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '$label:',
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            color: AppConstants.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentCard(Payment payment) {
    return Card(
      margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentReceiptScreen(payment: payment),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(AppEmojis.calculate),
                  SizedBox(width: AppConstants.paddingSmall),
                  Expanded(
                    child: Text(
                      '${payment.cutoffPeriod} ${AppStrings.cutoff}',
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeMedium,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: AppConstants.textSecondary,
                  ),
                ],
              ),
              SizedBox(height: AppConstants.paddingSmall),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: AppConstants.paidColor),
                  SizedBox(width: AppConstants.paddingSmall),
                  Text(
                    '${AppStrings.paidOn} ${DateFormat(AppConstants.dateFormat).format(payment.paidDate)}',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeSmall,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                ],
              ),
              Divider(height: AppConstants.paddingLarge),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.amount}:',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeSmall,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      Text(
                        '${AppConstants.currencySymbol}${payment.totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeLarge,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${AppStrings.transactions}:',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeSmall,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      Text(
                        '${payment.transactionCount} ${AppStrings.items}',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeMedium,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: AppConstants.paddingSmall),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentReceiptScreen(payment: payment),
                      ),
                    );
                  },
                  child: Text('[${AppStrings.viewDetails}]'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}