import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/models/payment.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Payment payment;

  const PaymentSuccessScreen({
    super.key,
    required this.payment,
  });

  Map<String, DateTime> _getNextCutoffDates() {
    final cutoffEnd = payment.cutoffEnd;
    
    // If current cutoff ends on 15th, next starts on 16th same month
    if (cutoffEnd.day == 15) {
      return {
        'start': DateTime(cutoffEnd.year, cutoffEnd.month, 16),
        'end': DateTime(cutoffEnd.year, cutoffEnd.month + 1, 0), // Last day of month
      };
    } else {
      // Current cutoff ends on last day of month, next starts on 1st of next month
      return {
        'start': DateTime(cutoffEnd.year, cutoffEnd.month + 1, 1),
        'end': DateTime(cutoffEnd.year, cutoffEnd.month + 1, 15),
      };
    }
  }

  String _getNextCutoffString() {
    final dates = _getNextCutoffDates();
    return '${DateFormat(AppConstants.dateFormatShort).format(dates['start']!)} - ${DateFormat(AppConstants.dateFormatShort).format(dates['end']!)}, ${dates['start']!.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppConstants.paddingLarge),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppConstants.postedColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 60,
                    color: AppConstants.postedColor,
                  ),
                ),
                SizedBox(height: AppConstants.paddingLarge),

                // Title
                Text(
                  AppStrings.paymentRecorded,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeXXLarge,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppConstants.paddingLarge),

                // Payment Details Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppConstants.paddingLarge),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          '${AppStrings.amountPaid}:',
                          '${AppConstants.currencySymbol}${payment.totalAmount.toStringAsFixed(2)}',
                        ),
                        Divider(height: AppConstants.paddingLarge),
                        
                        _buildDetailRow(
                          '${AppStrings.cutoff}:',
                          payment.cutoffPeriod,
                        ),
                        Divider(height: AppConstants.paddingLarge),
                        
                        _buildDetailRow(
                          '${AppStrings.transactions}:',
                          payment.transactionCount.toString(),
                        ),
                        Divider(height: AppConstants.paddingLarge),
                        
                        _buildDetailRow(
                          'Date:',
                          DateFormat(AppConstants.dateFormat).format(payment.paidDate),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: AppConstants.paddingLarge),

                // Next Cutoff Info
                Container(
                  padding: EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(AppEmojis.calendar),
                          SizedBox(width: AppConstants.paddingSmall),
                          Text(
                            '${AppStrings.nextCutoffReady}:',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeMedium,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppConstants.paddingSmall),
                      Text(
                        _getNextCutoffString(),
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeLarge,
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppConstants.paddingXLarge),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Go back to home and refresh
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(AppConstants.paddingMedium),
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      AppStrings.backToHome,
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
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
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
}