import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';
import 'package:uuid/uuid.dart';

class InstallmentService {
  /// Check and generate missing installment transactions
  /// Returns the number of transactions created
  static Future<int> checkAndGenerateInstallments() async {
    int totalCreated = 0;

    // Get all transactions
    final allTransactions = DatabaseService.getAllTransactions();

    // Group installment transactions by series
    final installmentSeries = _groupInstallmentSeries(allTransactions);

    // For each series, check and generate missing installments
    for (final series in installmentSeries) {
      final created = await _generateMissingInstallments(series);
      totalCreated += created;
    }

    return totalCreated;
  }

  /// Group transactions into installment series
  static List<List<Transaction>> _groupInstallmentSeries(
      List<Transaction> transactions) {
    // Filter only installment transactions
    final installments = transactions
        .where((t) => t.installmentTotal != null && t.installmentTotal! > 0)
        .toList();

    // Group by merchant name, amount, and installment total
    final Map<String, List<Transaction>> grouped = {};

    for (final transaction in installments) {
      // Create a unique key for this installment series
      // Key format: "merchant_amount_total"
      final key = '${transaction.merchant}_${transaction.amount}_${transaction.installmentTotal}';

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(transaction);
    }

    // Convert to list of series
    return grouped.values.toList();
  }

  /// Generate missing installments for a series
  static Future<int> _generateMissingInstallments(
      List<Transaction> series) async {
    if (series.isEmpty) return 0;

    // Sort by installmentCurrent to find the origin
    series.sort((a, b) => (a.installmentCurrent ?? 0).compareTo(b.installmentCurrent ?? 0));

    // Find the origin transaction (installmentCurrent == 1)
    final origin = series.firstWhere(
      (t) => t.installmentCurrent == 1,
      orElse: () => series.first,
    );

    // If no origin found (installment 1 deleted), stop
    if (origin.installmentCurrent != 1) {
      return 0;
    }

    final merchantName = origin.merchant;
    final amount = origin.amount;
    final installmentTotal = origin.installmentTotal!;
    final now = DateTime.now();

    // Get existing installment numbers
    final existingNumbers =
        series.map((t) => t.installmentCurrent ?? 0).toSet();

    int created = 0;

    // Check each installment from 2 to total
    for (int i = 2; i <= installmentTotal; i++) {
      // Skip if already exists
      if (existingNumbers.contains(i)) continue;

      // Calculate expected date for this installment
      // Add (i-1) months to the origin date
      final expectedDate = DateTime(
        origin.date.year,
        origin.date.month + (i - 1),
        origin.date.day,
      );

      // Only create if expected date has passed or is today
      if (expectedDate.isAfter(now)) {
        // Stop here - don't create future installments yet
        break;
      }

      // Create the installment transaction
      final newInstallment = Transaction(
        id: const Uuid().v4(),
        date: expectedDate,
        merchant: merchantName, // Keep the same merchant name
        amount: amount,
        type: TransactionType.installment,
        status: TransactionStatus.unposted,
        isPaid: false,
        installmentCurrent: i,
        installmentTotal: installmentTotal,
        createdAt: DateTime.now(),
      );

      await DatabaseService.addTransaction(newInstallment);
      created++;
    }

    return created;
  }

  /// Get installment summary for a transaction
  static Map<String, dynamic> getInstallmentSummary(Transaction transaction) {
    if (transaction.installmentTotal == null) {
      return {
        'isInstallment': false,
      };
    }

    final allTransactions = DatabaseService.getAllTransactions();

    // Find all transactions in this series (same merchant, amount, and installment total)
    final seriesTransactions = allTransactions.where((t) {
      return t.merchant == transaction.merchant &&
             t.amount == transaction.amount &&
             t.installmentTotal == transaction.installmentTotal;
    }).toList();

    final paidCount = seriesTransactions.where((t) => t.isPaid).length;
    final totalCount = transaction.installmentTotal!;

    return {
      'isInstallment': true,
      'current': transaction.installmentCurrent,
      'total': totalCount,
      'paidCount': paidCount,
      'remainingCount': totalCount - paidCount,
      'merchant': transaction.merchant,
    };
  }
}