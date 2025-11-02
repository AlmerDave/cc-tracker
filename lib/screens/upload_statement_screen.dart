import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/services/ai_service.dart';
import 'package:cc_tracker/services/duplicate_service.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/screens/preview_transactions_screen.dart';
import 'package:cc_tracker/widgets/error_dialog.dart';
import 'package:lottie/lottie.dart';

class UploadStatementScreen extends StatefulWidget {
  const UploadStatementScreen({super.key});

  @override
  State<UploadStatementScreen> createState() => _UploadStatementScreenState();
}

class _UploadStatementScreenState extends State<UploadStatementScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isProcessing = false;
  double _progress = 0.0;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    // Initialize AI Service
    try {
      AIService.init();
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showError(e.toString());
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2000,
        maxHeight: 2000,
        imageQuality: 85,
      );

      if (image == null) {
        return;
      }

      setState(() {
        _isProcessing = true;
        _progress = 0.0;
        _statusMessage = AppStrings.extracting;
      });

      final Uint8List imageBytes = await image.readAsBytes();

      setState(() {
        _progress = 0.25;
        _statusMessage = AppStrings.scanningTransactions;
      });

      await Future.delayed(Duration(milliseconds: 500));

      List<Transaction> extractedTransactions;
      try {
        extractedTransactions = await AIService.extractTransactionsFromImage(imageBytes);
      } catch (e) {
        setState(() {
          _isProcessing = false;
        });

        if (mounted) {
          await ErrorDialog.show(
            context,
            title: 'AI Extraction Failed',
            message: 'Could not extract transactions from the image. Please ensure:\n'
                '• Image is clear and readable\n'
                '• Text is not blurry\n'
                '• Gemini API key is configured\n\n'
                'Error: ${e.toString()}',
            onRetry: _pickImage,
          );
        }
        return;
      }

      if (extractedTransactions.isEmpty) {
        setState(() {
          _isProcessing = false;
        });

        if (mounted) {
          await ErrorDialog.show(
            context,
            title: 'No Transactions Found',
            message: 'No transactions could be extracted from the image. '
                'Please try with a different image or add transactions manually.',
            onRetry: _pickImage,
          );
        }
        return;
      }

      setState(() {
        _progress = 0.75;
        _statusMessage = AppStrings.detectingDuplicates;
      });

      await Future.delayed(Duration(milliseconds: 500));

      final results = DuplicateService.detectDuplicates(extractedTransactions);
      final uniqueTransactions = results['unique'] ?? [];
      final duplicateTransactions = results['duplicates'] ?? [];

      setState(() {
        _progress = 1.0;
        _statusMessage = AppStrings.almostDone;
      });

      await Future.delayed(Duration(milliseconds: 500));

      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PreviewTransactionsScreen(
              uniqueTransactions: uniqueTransactions,
              duplicateTransactions: duplicateTransactions,
            ),
          ),
        );

        if (result == true && mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        await ErrorDialog.show(
          context,
          title: 'Upload Error',
          message: 'An unexpected error occurred: ${e.toString()}',
          onRetry: _pickImage,
        );
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
        duration: Duration(seconds: 5),
      ),
    );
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
            Text(AppEmojis.camera),
            SizedBox(width: AppConstants.paddingSmall),
            Text(_isProcessing
                ? AppStrings.processing
                : AppStrings.uploadTitle),
          ],
        ),
      ),
      body: _isProcessing ? _buildProcessingView() : _buildUploadView(),
    );
  }

  Widget _buildUploadView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gallery Icon
            InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                  border: Border.all(
                    color: AppConstants.primaryColor,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image,
                      size: 80,
                      color: AppConstants.primaryColor,
                    ),
                    SizedBox(height: AppConstants.paddingMedium),
                    Text(
                      AppStrings.selectImage,
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeLarge,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppConstants.paddingXLarge),

            // Tips
            Container(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('💡'),
                      SizedBox(width: AppConstants.paddingSmall),
                      Text(
                        'Tips:',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeLarge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppConstants.paddingMedium),
                  _buildTipRow(AppStrings.tipChooseClear),
                  _buildTipRow(AppStrings.tipEnsureReadable),
                  _buildTipRow(AppStrings.tipAiExtract),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipRow(String tip) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Text(
        tip,
        style: TextStyle(
          fontSize: AppConstants.fontSizeMedium,
          color: AppConstants.textSecondary,
        ),
      ),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Robot Lottie Animation (UPDATED)
            Lottie.asset(
              AppAnimations.robotProcessing,
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            SizedBox(height: AppConstants.paddingLarge),

            // Status Message
            Text(
              _statusMessage,
              style: TextStyle(
                fontSize: AppConstants.fontSizeLarge,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppConstants.paddingXLarge),

            // Progress Bar
            LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppConstants.primaryColor,
              ),
              minHeight: 8,
            ),
            SizedBox(height: AppConstants.paddingMedium),

            // Progress Percentage
            Text(
              '${(_progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: AppConstants.fontSizeXLarge,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
            SizedBox(height: AppConstants.paddingXLarge),

            // Status Icons
            _buildStatusIcon(
              '✓ ${AppStrings.scanningTransactions}',
              _progress >= 0.25,
            ),
            SizedBox(height: AppConstants.paddingSmall),
            _buildStatusIcon(
              '✓ ${AppStrings.detectingDuplicates}',
              _progress >= 0.75,
            ),
            SizedBox(height: AppConstants.paddingSmall),
            _buildStatusIcon(
              '⏳ ${AppStrings.almostDone}',
              _progress >= 1.0,
            ),
            SizedBox(height: AppConstants.paddingXLarge),

            // Please Wait
            Text(
              AppStrings.pleaseWait,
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

  Widget _buildStatusIcon(String text, bool isComplete) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isComplete ? AppConstants.postedColor : Colors.grey,
          size: AppConstants.iconSizeSmall,
        ),
        SizedBox(width: AppConstants.paddingSmall),
        Text(
          text,
          style: TextStyle(
            fontSize: AppConstants.fontSizeMedium,
            color: isComplete ? AppConstants.textPrimary : AppConstants.textSecondary,
          ),
        ),
      ],
    );
  }
}