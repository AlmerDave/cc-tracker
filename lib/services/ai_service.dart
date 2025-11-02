import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cc_tracker/config/constants.dart';
import 'package:cc_tracker/config/ai_generative_constants.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'dart:async';

class AIService {
  static GenerativeModel? _model;

  // Initialize the AI model
  static void init() {
    if (AppAiConstants.geminiApiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      throw Exception(AppStrings.errorApiKey);
    }

    _model = GenerativeModel(
      model: AppAiConstants.geminiModel,
      apiKey: AppAiConstants.geminiApiKey,
    );
  }

  // Extract transactions from statement image
  static Future<List<Transaction>> extractTransactionsFromImage(
    Uint8List imageBytes,
  ) async {
    if (_model == null) {
      try {
        init();
      } catch (e) {
        throw Exception(
          'API Key Error: Please configure your Gemini API key in lib/config/constants.dart\n\n'
          'Get your API key from: https://aistudio.google.com/app/apikey'
        );
      }
    }

    try {
      final prompt = _buildPrompt();
      final imagePart = DataPart('image/jpeg', imageBytes);
      final content = [
        Content.multi([
          TextPart(prompt),
          imagePart,
        ])
      ];

      final response = await _model!.generateContent(content).timeout(
        Duration(seconds: 60),
        onTimeout: () {
          throw Exception('Request timed out. Please check your internet connection and try again.');
        },
      );

      final responseText = response.text;

      if (responseText == null || responseText.isEmpty) {
        throw Exception(
          'No response from AI. The image might be:\n'
          '• Too blurry or unclear\n'
          '• Missing transaction information\n'
          '• In an unsupported format'
        );
      }

      final transactions = _parseTransactionsFromJson(responseText);

      if (transactions.isEmpty) {
        throw Exception(
          'No valid transactions found in the image.\n'
          'Please ensure the image contains clear transaction data.'
        );
      }

      return transactions;
    } on TimeoutException {
      throw Exception(
        'Request timed out after 60 seconds.\n'
        'Please check your internet connection and try again.'
      );
    } catch (e) {
      if (e.toString().contains('API key')) {
        rethrow;
      }
      if (e.toString().contains('timed out')) {
        rethrow;
      }
      throw Exception('AI Extraction Error: ${e.toString()}');
    }
  }

  // Build the extraction prompt
  static String _buildPrompt() {
    return '''
You are a credit card statement parser. Extract ALL transaction details from this credit card statement image.

IMPORTANT INSTRUCTIONS:
1. Extract ONLY transactions (charges, installments, payments)
2. DO NOT include: headers, totals, balance information, or summary sections
3. For installments, look for patterns like "INSTL 1/12" or "INSTALLMENT 2 OF 6"
4. Return ONLY a valid JSON array, no markdown formatting or code blocks

REQUIRED JSON FORMAT:
[
  {
    "date": "YYYY-MM-DD",
    "merchant": "MERCHANT NAME",
    "amount": 1234.56,
    "type": "charge|installment|payment",
    "status": "posted|unposted",
    "installmentCurrent": 1,
    "installmentTotal": 12
  }
]

FIELD RULES:
- date: Must be YYYY-MM-DD format
- merchant: Clean merchant name (uppercase, no extra spaces)
- amount: Positive number with 2 decimals
- type: "charge" (regular purchase), "installment" (monthly payment plan), "payment" (credit card payment)
- status: "posted" (confirmed by bank) or "unposted" (pending)
- installmentCurrent: Only for installment type, current month number
- installmentTotal: Only for installment type, total months

DETECTION RULES:
- Posted transactions: Usually shown in regular font
- Unposted transactions: Often marked with asterisk (*) or in different section
- Installments: Look for "INSTL", "INSTALLMENT", "X/Y" patterns
- Payments: Look for "PAYMENT", "CR", or negative amounts

Return ONLY the JSON array, nothing else.
''';
  }

  // Parse transactions from JSON response
  static List<Transaction> _parseTransactionsFromJson(String jsonString) {
    try {
      // Clean the response - remove markdown code blocks if present
      String cleanJson = jsonString.trim();
      
      // Remove markdown code blocks
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson.substring(7);
      } else if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.substring(3);
      }
      
      if (cleanJson.endsWith('```')) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      
      cleanJson = cleanJson.trim();

      // Parse JSON
      final dynamic decoded = json.decode(cleanJson);
      
      if (decoded is! List) {
        throw Exception('Expected JSON array');
      }

      final List<Transaction> transactions = [];
      final uuid = Uuid();

      for (var item in decoded) {
        if (item is! Map<String, dynamic>) {
          continue;
        }

        try {
          // Parse date
          final dateStr = item['date'] as String?;
          if (dateStr == null) continue;
          final date = DateTime.parse(dateStr);

          // Parse merchant
          final merchant = (item['merchant'] as String?)?.trim();
          if (merchant == null || merchant.isEmpty) continue;

          // Parse amount
          final amount = _parseAmount(item['amount']);
          if (amount == null || amount <= 0) continue;

          // Parse type
          final typeStr = (item['type'] as String?)?.toLowerCase();
          TransactionType type;
          switch (typeStr) {
            case 'installment':
              type = TransactionType.installment;
              break;
            case 'payment':
              type = TransactionType.payment;
              break;
            default:
              type = TransactionType.charge;
          }

          // Parse status
          final statusStr = (item['status'] as String?)?.toLowerCase();
          TransactionStatus status;
          switch (statusStr) {
            case 'posted':
              status = TransactionStatus.posted;
              break;
            default:
              status = TransactionStatus.unposted;
          }

          // Parse installment details
          int? installmentCurrent;
          int? installmentTotal;
          
          if (type == TransactionType.installment) {
            installmentCurrent = _parseInt(item['installmentCurrent']);
            installmentTotal = _parseInt(item['installmentTotal']);
            
            // Validate installment data
            if (installmentCurrent == null || installmentTotal == null ||
                installmentCurrent <= 0 || installmentTotal <= 0 ||
                installmentCurrent > installmentTotal) {
              // Invalid installment data, skip this transaction
              continue;
            }
          }

          // Create transaction
          final transaction = Transaction(
            id: uuid.v4(),
            date: date,
            merchant: merchant,
            amount: amount,
            type: type,
            status: status,
            isPaid: false,
            installmentCurrent: installmentCurrent,
            installmentTotal: installmentTotal,
            createdAt: DateTime.now(),
          );

          transactions.add(transaction);
        } catch (e) {
          print('Error parsing transaction item: $e');
          // Skip invalid transaction
          continue;
        }
      }

      return transactions;
    } catch (e) {
      print('Error parsing JSON: $e');
      throw Exception('Failed to parse AI response: $e');
    }
  }

  // Helper to parse amount
  static double? _parseAmount(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  // Helper to parse int
  static int? _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    if (value is double) {
      return value.toInt();
    }
    return null;
  }
}