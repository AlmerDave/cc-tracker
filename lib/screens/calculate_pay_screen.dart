import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/screens/payment_success_screen.dart';
import 'package:uuid/uuid.dart';
import 'package:cc_tracker/models/payment.dart';
import 'package:cc_tracker/widgets/loading_overlay.dart';
import 'package:cc_tracker/utils/snackbar_helper.dart';
import 'package:cc_tracker/widgets/error_dialog.dart';

class CalculatePayScreen extends StatefulWidget {
  final DateTime cutoffStart;
  final DateTime cutoffEnd;

  const CalculatePayScreen({
    super.key,
    required this.cutoffStart,
    required this.cutoffEnd,
  });

  @override
  State<CalculatePayScreen> createState() => _CalculatePayScreenState();
}

class _CalculatePayScreenState extends State<CalculatePayScreen> {
  late List<Transaction> _postedTransactions;
  late List<Transaction> _unpostedTransactions;
  final Map<String, UnpostedDecision> _unpostedDecisions = {};

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  void _loadTransactions() {
    // CHANGED: Get ALL unpaid transactions, not just for cutoff period
    _postedTransactions = DatabaseService.getAllPostedUnpaid();
    _unpostedTransactions = DatabaseService.getAllUnposted();

    // Initialize unposted decisions
    for (var transaction in _unpostedTransactions) {
      _unpostedDecisions[transaction.id] = UnpostedDecision.decideLater;
    }
  }

  double _calculateTotal() {
    double total = 0.0;

    // Add all posted transactions
    for (var transaction in _postedTransactions) {
      total += transaction.amount;
    }

    // Add approved unposted transactions
    for (var transaction in _unpostedTransactions) {
      if (_unpostedDecisions[transaction.id] == UnpostedDecision.yes) {
        total += transaction.amount;
      }
    }

    return total;
  }

  double _getPostedTotal() {
    return _postedTransactions.fold(0.0, (sum, t) => sum + t.amount);
  }

  double _getApprovedUnpostedTotal() {
    double total = 0.0;
    for (var transaction in _unpostedTransactions) {
      if (_unpostedDecisions[transaction.id] == UnpostedDecision.yes) {
        total += transaction.amount;
      }
    }
    return total;
  }

  int _getApprovedUnpostedCount() {
    return _unpostedDecisions.values
        .where((d) => d == UnpostedDecision.yes)
        .length;
  }

  int _getExcludedUnpostedCount() {
    return _unpostedDecisions.values
        .where((d) => d == UnpostedDecision.no)
        .length;
  }

  void _showConfirmationDialog() {
    final total = _calculateTotal();
    final postedCount = _postedTransactions.length;
    final approvedUnpostedCount = _getApprovedUnpostedCount();
    final excludedUnpostedCount = _getExcludedUnpostedCount();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Text(AppEmojis.calculate),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.confirmPayment),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(),
              SizedBox(height: AppConstants.paddingSmall),
              
              Text(
                AppStrings.aboutToMarkPaid,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: AppConstants.paddingMedium),

              // Details
              Text('• $postedCount ${AppStrings.postedTransactionsCount}'),
              if (approvedUnpostedCount > 0)
                Text('• $approvedUnpostedCount ${approvedUnpostedCount == 1 ? AppStrings.unpostedItemApproved : AppStrings.unpostedItemsApproved}'),
              Text('• ${AppStrings.totalToPay}: ${AppConstants.currencySymbol}${total.toStringAsFixed(2)}'),
              Text('• ${AppStrings.cutoff}: ${_getCutoffString()}'),
              SizedBox(height: AppConstants.paddingMedium),

              if (excludedUnpostedCount > 0)
                Text(
                  '$excludedUnpostedCount ${excludedUnpostedCount == 1 ? AppStrings.unpostedItemExcluded : AppStrings.unpostedItemsExcluded}',
                  style: TextStyle(
                    color: AppConstants.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processPayment();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

Future<void> _processPayment() async {
  // Show loading
  LoadingOverlay.show(context, message: 'Processing payment...');

  try {
    final List<String> transactionIds = [];

    // Add all posted transactions
    transactionIds.addAll(_postedTransactions.map((t) => t.id));

    // Add approved unposted transactions
    for (var transaction in _unpostedTransactions) {
      if (_unpostedDecisions[transaction.id] == UnpostedDecision.yes) {
        transactionIds.add(transaction.id);
      }
    }

    if (transactionIds.isEmpty) {
      if (mounted) {
        LoadingOverlay.hide(context);
        SnackbarHelper.showWarning(context, 'No transactions selected for payment');
      }
      return;
    }

    // Mark transactions as paid
    await DatabaseService.markTransactionsAsPaid(transactionIds);

    // Create payment record
    final payment = Payment(
      id: const Uuid().v4(),
      cutoffStart: widget.cutoffStart,
      cutoffEnd: widget.cutoffEnd,
      totalAmount: _calculateTotal(),
      transactionIds: transactionIds,
      paidDate: DateTime.now(),
      createdAt: DateTime.now(),
      transactionCount: transactionIds.length,
      postedAmount: _getPostedTotal(),
      unpostedAmount: _getApprovedUnpostedTotal(),
    );

    await DatabaseService.addPayment(payment);

    // Hide loading and navigate to success screen
    if (mounted) {
      LoadingOverlay.hide(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentSuccessScreen(payment: payment),
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      LoadingOverlay.hide(context);
      await ErrorDialog.show(
        context,
        title: 'Payment Failed',
        message: 'Failed to process payment: ${e.toString()}',
        onRetry: _processPayment,
      );
    }
  }
}

  String _getCutoffString() {
    return '${DateFormat(AppConstants.dateFormatShort).format(widget.cutoffStart)} - ${DateFormat(AppConstants.dateFormatShort).format(widget.cutoffEnd)}, ${widget.cutoffStart.year}';
  }

  @override
  Widget build(BuildContext context) {
    final total = _calculateTotal();
    final postedTotal = _getPostedTotal();
    final approvedUnpostedTotal = _getApprovedUnpostedTotal();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Text(AppEmojis.calculate),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.calculatePayment),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              children: [
                // CHANGED: Updated label to reflect all unpaid transactions
                _buildSectionHeader('Payment Period Reference'),
                Text(
                  _getCutoffString(),
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: AppConstants.textSecondary,
                  ),
                ),
                SizedBox(height: AppConstants.paddingSmall),
                Text(
                  'Showing all unpaid transactions',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeSmall,
                    color: AppConstants.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                SizedBox(height: AppConstants.paddingLarge),

                // Posted Transactions
                if (_postedTransactions.isNotEmpty) ...[
                  _buildSectionHeader(
                    '✅ ${AppStrings.postedTransactionsTitle} (${_postedTransactions.length})',
                  ),
                  ..._postedTransactions.map((transaction) {
                    return _buildPostedTransactionCard(transaction);
                  }).toList(),
                  
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingMedium,
                            vertical: AppConstants.paddingSmall,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.grey.shade400),
                            ),
                          ),
                          child: Text(
                            '${AppStrings.subtotal}: ${AppConstants.currencySymbol}${postedTotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeMedium,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Show message if no posted transactions
                if (_postedTransactions.isEmpty) ...[
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppConstants.paddingLarge),
                      child: Center(
                        child: Text(
                          '✓ No unpaid posted transactions',
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeMedium,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingMedium),
                ],

                // Unposted Transactions
                if (_unpostedTransactions.isNotEmpty) ...[
                  SizedBox(height: AppConstants.paddingMedium),
                  _buildSectionHeader(
                    '⚠️  ${AppStrings.unpostedItemsTitle}',
                  ),
                  ..._unpostedTransactions.map((transaction) {
                    return _buildUnpostedTransactionCard(transaction);
                  }).toList(),
                ],

                SizedBox(height: AppConstants.paddingLarge),
              ],
            ),
          ),

          // Total and Action Button
          Container(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Total Display
                Container(
                  padding: EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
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
                        '${AppConstants.currencySymbol}${total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeXXLarge + 8,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                      if (approvedUnpostedTotal > 0) ...[
                        SizedBox(height: AppConstants.paddingSmall),
                        Text(
                          '(Posted: ${AppConstants.currencySymbol}${postedTotal.toStringAsFixed(2)} + Unposted: ${AppConstants.currencySymbol}${approvedUnpostedTotal.toStringAsFixed(2)})',
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeSmall,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: AppConstants.paddingMedium),

                // Mark as Paid Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_postedTransactions.isEmpty && _getApprovedUnpostedCount() == 0)
                        ? null
                        : _showConfirmationDialog,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: Text(
                      '✓ ${AppStrings.markAsPaid}',
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeLarge,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppConstants.fontSizeLarge,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPostedTransactionCard(Transaction transaction) {
    return Card(
      margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: ListTile(
        leading: Icon(
          Icons.check_circle,
          color: AppConstants.postedColor,
        ),
        title: Text(
          '${DateFormat(AppConstants.dateFormatShort).format(transaction.date)} • ${transaction.merchant}',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: Text(
          '${AppConstants.currencySymbol}${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildUnpostedTransactionCard(Transaction transaction) {
    return Card(
      margin: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      color: AppConstants.unpostedColor.withOpacity(0.05),
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '📦 ${DateFormat(AppConstants.dateFormatShort).format(transaction.date)} • ${transaction.merchant}',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Text(
                  '${AppConstants.currencySymbol}${transaction.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Text(
              AppStrings.unpostedQuestion,
              style: TextStyle(
                fontSize: AppConstants.fontSizeSmall,
                color: AppConstants.textSecondary,
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Row(
              children: [
                Expanded(
                  child: _buildDecisionButton(
                    transaction.id,
                    UnpostedDecision.yes,
                    AppStrings.yes,
                  ),
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Expanded(
                  child: _buildDecisionButton(
                    transaction.id,
                    UnpostedDecision.no,
                    AppStrings.no,
                  ),
                ),
                SizedBox(width: AppConstants.paddingSmall),
                Expanded(
                  child: _buildDecisionButton(
                    transaction.id,
                    UnpostedDecision.decideLater,
                    AppStrings.decideLater,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionButton(
    String transactionId,
    UnpostedDecision decision,
    String label,
  ) {
    final isSelected = _unpostedDecisions[transactionId] == decision;

    return InkWell(
      onTap: () {
        setState(() {
          _unpostedDecisions[transactionId] = decision;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: AppConstants.paddingSmall),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryColor : Colors.white,
          border: Border.all(
            color: isSelected ? AppConstants.primaryColor : Colors.grey.shade400,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppConstants.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: AppConstants.fontSizeSmall,
            ),
          ),
        ),
      ),
    );
  }
}

enum UnpostedDecision {
  yes,
  no,
  decideLater,
}