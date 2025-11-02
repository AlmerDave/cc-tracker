import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:cc_tracker/screens/add_transaction_screen.dart';
import 'package:cc_tracker/screens/upload_statement_screen.dart';
import 'package:cc_tracker/screens/calculate_pay_screen.dart';
import 'package:cc_tracker/utils/snackbar_helper.dart';
import 'package:cc_tracker/services/installment_service.dart';
import 'package:cc_tracker/utils/dialog_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

Future<void> _loadData() async {
  try {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Simulate a brief delay to show loading state
    await Future.delayed(Duration(milliseconds: 300));

    // Check and generate missing installments
    final installmentsCreated = await InstallmentService.checkAndGenerateInstallments();

    // Show notification if installments were created
    if (installmentsCreated > 0 && mounted) {
      // Show loading dialog
      DialogHelper.showInstallmentGenerationDialog(
        context,
        count: installmentsCreated,
      );

      // Wait a bit to show the dialog
      await Future.delayed(Duration(milliseconds: 1500));

      // Close the dialog
      if (mounted) {
        Navigator.of(context).pop();

        // Show success message
        SnackbarHelper.showSuccess(
          context,
          '✅ Created $installmentsCreated installment transaction${installmentsCreated != 1 ? 's' : ''}!',
        );
      }
    }

    // Data is loaded from Hive, which is synchronous
    // But we wrap it in try-catch for error handling
    final _ = DatabaseService.getAllTransactions();

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  } catch (e) {
    if (mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load data: ${e.toString()}';
      });
    }
  }
}

  Map<String, DateTime> _getCurrentCutoffDates() {
    final now = DateTime.now();
    final day = now.day;

    DateTime startDate;
    DateTime endDate;

    if (day >= AppConstants.cutoffDay2) {
      startDate = DateTime(now.year, now.month, AppConstants.cutoffDay2);
      endDate = DateTime(now.year, now.month + 1, 0);
    } else {
      startDate = DateTime(now.year, now.month, AppConstants.cutoffDay1);
      endDate = DateTime(now.year, now.month, 15);
    }

    return {'start': startDate, 'end': endDate};
  }

  String _getCutoffPeriodString(Map<String, DateTime> dates) {
    return '${DateFormat(AppConstants.dateFormatShort).format(dates['start']!)} - ${DateFormat(AppConstants.dateFormatShort).format(dates['end']!)}, ${dates['start']!.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Show error state
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              Image.asset(
                AppImages.appIcon,
                width: AppImages.iconSizeMedium,
                height: AppImages.iconSizeMedium,
              ),
              SizedBox(width: AppConstants.paddingSmall),
              Text(AppStrings.homeTitle),
            ],
          ),
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(AppConstants.paddingLarge),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: AppConstants.errorColor,
                ),
                SizedBox(height: AppConstants.paddingLarge),
                Text(
                  'Error Loading Data',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: AppConstants.paddingSmall),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: AppConstants.textSecondary,
                  ),
                ),
                SizedBox(height: AppConstants.paddingLarge),
                ElevatedButton.icon(
                  onPressed: _loadData,
                  icon: Icon(Icons.refresh),
                  label: Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingLarge,
                      vertical: AppConstants.paddingMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Show loading state
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              Text(AppEmojis.creditCard),
              SizedBox(width: AppConstants.paddingSmall),
              Text(AppStrings.homeTitle),
            ],
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.primaryColor,
                ),
              ),
              SizedBox(height: AppConstants.paddingMedium),
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeMedium,
                  color: AppConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Normal state - CHANGED: Get ALL unpaid transactions
    final cutoffDates = _getCurrentCutoffDates();
    final postedTransactions = DatabaseService.getAllPostedUnpaid();
    final unpostedTransactions = DatabaseService.getAllUnposted();
    final totalToPay = DatabaseService.calculateTotalUnpaid();

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset(
              AppImages.appIcon,
              width: AppImages.iconSizeMedium,
              height: AppImages.iconSizeMedium,
            ),
            SizedBox(width: AppConstants.paddingSmall),
            Text(AppStrings.homeTitle),
          ],
        ),
        actions: [
          IconButton(
            icon: Text(AppEmojis.bell,
                style: TextStyle(fontSize: AppConstants.iconSizeMedium)),
            onPressed: () {
              SnackbarHelper.showInfo(context, 'Notifications coming soon!');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCutoffCard(
                  cutoffDates,
                  totalToPay,
                  postedTransactions.length,
                  unpostedTransactions.length,
                ),
                SizedBox(height: AppConstants.paddingMedium),

                _buildActionButton(
                  icon: AppEmojis.camera,
                  label: AppStrings.uploadStatement,
                  onTap: () async {
                    try {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UploadStatementScreen(),
                        ),
                      );
                      if (result == true) {
                        await _loadData();
                        if (mounted) {
                          SnackbarHelper.showSuccess(
                            context,
                            'Statement uploaded successfully!',
                          );
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        SnackbarHelper.showError(
                          context,
                          'Failed to upload statement: ${e.toString()}',
                        );
                      }
                    }
                  },
                ),
                SizedBox(height: AppConstants.paddingSmall),

                _buildActionButton(
                  icon: AppEmojis.edit,
                  label: AppStrings.addManualTransaction,
                  onTap: () async {
                    try {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddTransactionScreen(),
                        ),
                      );
                      if (result == true) {
                        await _loadData();
                      }
                    } catch (e) {
                      if (mounted) {
                        SnackbarHelper.showError(
                          context,
                          'Error adding transaction: ${e.toString()}',
                        );
                      }
                    }
                  },
                ),
                SizedBox(height: AppConstants.paddingSmall),

                _buildActionButton(
                  icon: AppEmojis.calculate,
                  label: AppStrings.calculateAndPay,
                  onTap: () async {
                    try {
                      // CHANGED: Check if there are ANY unpaid transactions
                      if (postedTransactions.isEmpty && unpostedTransactions.isEmpty) {
                        SnackbarHelper.showWarning(
                          context,
                          'No unpaid transactions',
                        );
                        return;
                      }

                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CalculatePayScreen(
                            cutoffStart: cutoffDates['start']!,
                            cutoffEnd: cutoffDates['end']!,
                          ),
                        ),
                      );
                      await _loadData();
                    } catch (e) {
                      if (mounted) {
                        SnackbarHelper.showError(
                          context,
                          'Error processing payment: ${e.toString()}',
                        );
                      }
                    }
                  },
                ),
                SizedBox(height: AppConstants.paddingLarge),

                _buildQuickStats(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCutoffCard(
    Map<String, DateTime> cutoffDates,
    double totalToPay,
    int postedCount,
    int unpostedCount,
  ) {
    return Card(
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
                Text(AppEmojis.calendar),
                SizedBox(width: AppConstants.paddingSmall),
                // CHANGED: Updated label
                Text(
                  'Current Period',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Column(
                children: [
                  Text(
                    _getCutoffPeriodString(cutoffDates),
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeMedium,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingLarge),

                  // CHANGED: Updated label to reflect all unpaid
                  Text(
                    '${AppEmojis.money} Total Outstanding Balance',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeMedium,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingSmall),
                  Text(
                    '${AppConstants.currencySymbol} ${totalToPay.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: AppConstants.fontSizeXXLarge + 8,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingLarge),

                  // CHANGED: Updated label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${AppEmojis.chart} $postedCount Unpaid Transaction${postedCount != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeMedium,
                          color: AppConstants.postedColor,
                        ),
                      ),
                    ],
                  ),
                  if (unpostedCount > 0) ...[
                    SizedBox(height: AppConstants.paddingSmall),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${AppEmojis.warning} $unpostedCount Unposted (Review Needed)',
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeMedium,
                            color: AppConstants.unpostedColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(icon,
                style: TextStyle(fontSize: AppConstants.iconSizeMedium)),
            SizedBox(width: AppConstants.paddingMedium),
            Text(
              label,
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final totalTransactions = DatabaseService.getTransactionCount();
    final lastPayment = DatabaseService.getLastPayment();

    return Card(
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
                Text(AppEmojis.list),
                SizedBox(width: AppConstants.paddingSmall),
                Text(
                  AppStrings.quickStats,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppConstants.paddingMedium),

            if (lastPayment != null) ...[
              _buildStatRow(
                '${AppStrings.lastPayment}:',
                '${DateFormat(AppConstants.dateFormatShort).format(lastPayment.paidDate)} (${AppConstants.currencySymbol}${lastPayment.totalAmount.toStringAsFixed(2)})',
              ),
              Divider(height: AppConstants.paddingLarge),
            ],

            _buildStatRow(
              '${AppStrings.totalTransactions}:',
              totalTransactions.toString(),
            ),

            if (lastPayment == null) ...[
              Divider(height: AppConstants.paddingLarge),
              _buildStatRow(
                'Status:',
                'Ready to track! 🚀',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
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
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}