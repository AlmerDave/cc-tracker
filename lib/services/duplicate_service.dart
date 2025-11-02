import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/services/database_service.dart';

class DuplicateService {
  // Check for duplicates and separate new vs duplicate transactions
  static Map<String, List<Transaction>> detectDuplicates(
    List<Transaction> newTransactions,
  ) {
    final existingTransactions = DatabaseService.getAllTransactions();
    final List<Transaction> uniqueTransactions = [];
    final List<DuplicateInfo> duplicates = [];

    for (var newTxn in newTransactions) {
      final duplicate = _findDuplicate(newTxn, existingTransactions);
      
      if (duplicate != null) {
        duplicates.add(DuplicateInfo(
          transaction: newTxn,
          original: duplicate,
        ));
      } else {
        uniqueTransactions.add(newTxn);
      }
    }

    return {
      'unique': uniqueTransactions,
      'duplicates': duplicates.map((d) => d.transaction).toList(),
    };
  }

  // Find if a transaction is a duplicate
  static Transaction? _findDuplicate(
    Transaction newTxn,
    List<Transaction> existingTransactions,
  ) {
    for (var existing in existingTransactions) {
      // Check if same date, merchant, and amount
      if (_isSameDate(newTxn.date, existing.date) &&
          _isSameMerchant(newTxn.merchant, existing.merchant) &&
          _isSameAmount(newTxn.amount, existing.amount)) {
        return existing;
      }
    }
    return null;
  }

  // Compare dates (same day)
  static bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  // Compare merchants (case-insensitive, ignore extra spaces)
  static bool _isSameMerchant(String merchant1, String merchant2) {
    final clean1 = merchant1.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    final clean2 = merchant2.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    return clean1 == clean2;
  }

  // Compare amounts (with small tolerance for floating point)
  static bool _isSameAmount(double amount1, double amount2) {
    return (amount1 - amount2).abs() < 0.01;
  }

  // Get original transaction for a duplicate
  static Transaction? getOriginalTransaction(Transaction duplicate) {
    final allTransactions = DatabaseService.getAllTransactions();
    return _findDuplicate(duplicate, allTransactions);
  }
}

class DuplicateInfo {
  final Transaction transaction;
  final Transaction original;

  DuplicateInfo({
    required this.transaction,
    required this.original,
  });
}