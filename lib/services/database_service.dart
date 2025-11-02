import 'package:hive_flutter/hive_flutter.dart';
import 'package:cc_tracker/models/transaction.dart';
import 'package:cc_tracker/models/payment.dart';

class DatabaseService {
  static const String _transactionsBox = 'transactions';
  static const String _paymentsBox = 'payments';
  
  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
    Hive.registerAdapter(TransactionStatusAdapter());
    Hive.registerAdapter(PaymentAdapter());
    
    // Open boxes
    await Hive.openBox<Transaction>(_transactionsBox);
    await Hive.openBox<Payment>(_paymentsBox);
  }

  // Get transactions box
  static Box<Transaction> get _transactionsBoxInstance => 
      Hive.box<Transaction>(_transactionsBox);

  // Get payments box
  static Box<Payment> get _paymentsBoxInstance => 
      Hive.box<Payment>(_paymentsBox);

  // ========== TRANSACTION METHODS ==========

  // Add transaction
  static Future<void> addTransaction(Transaction transaction) async {
    await _transactionsBoxInstance.put(transaction.id, transaction);
  }

  // Get all transactions
  static List<Transaction> getAllTransactions() {
    return _transactionsBoxInstance.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Newest first
  }

  // Get transaction by ID
  static Transaction? getTransaction(String id) {
    return _transactionsBoxInstance.get(id);
  }

  // Update transaction
  static Future<void> updateTransaction(Transaction transaction) async {
    await _transactionsBoxInstance.put(transaction.id, transaction);
  }

  // Delete transaction
  static Future<void> deleteTransaction(String id) async {
    await _transactionsBoxInstance.delete(id);
  }

  // Get transactions for current cutoff
  static List<Transaction> getTransactionsForCutoff(DateTime startDate, DateTime endDate) {
    return _transactionsBoxInstance.values.where((transaction) {
      return transaction.date.isAfter(startDate.subtract(Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(Duration(days: 1)));
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get unpaid transactions
  static List<Transaction> getUnpaidTransactions() {
    return _transactionsBoxInstance.values.where((t) => !t.isPaid).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get posted unpaid transactions for current cutoff
  static List<Transaction> getPostedUnpaidForCutoff(DateTime startDate, DateTime endDate) {
    return _transactionsBoxInstance.values.where((transaction) {
      return !transaction.isPaid &&
             transaction.status == TransactionStatus.posted &&
             transaction.date.isAfter(startDate.subtract(Duration(days: 1))) &&
             transaction.date.isBefore(endDate.add(Duration(days: 1)));
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get unposted transactions for current cutoff
  static List<Transaction> getUnpostedForCutoff(DateTime startDate, DateTime endDate) {
    return _transactionsBoxInstance.values.where((transaction) {
      return transaction.status == TransactionStatus.unposted &&
            transaction.date.isAfter(startDate.subtract(Duration(days: 1))) &&
            transaction.date.isBefore(endDate.add(Duration(days: 1)));
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Calculate total for posted unpaid transactions (for specific cutoff period)
  static double calculatePostedUnpaidTotal(DateTime startDate, DateTime endDate) {
    final transactions = getPostedUnpaidForCutoff(startDate, endDate);
    return transactions.fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // ADDED: Calculate total for ALL unpaid transactions (regardless of date)
  static double calculateTotalUnpaid() {
    return _transactionsBoxInstance.values
        .where((transaction) =>
            !transaction.isPaid &&
            transaction.status == TransactionStatus.posted &&
            transaction.type != TransactionType.payment) // Exclude payment transactions
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // ADDED: Get ALL posted unpaid transactions (regardless of date)
  static List<Transaction> getAllPostedUnpaid() {
    return _transactionsBoxInstance.values.where((transaction) {
      return !transaction.isPaid &&
             transaction.status == TransactionStatus.posted &&
             transaction.type != TransactionType.payment;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ADDED: Get ALL unposted transactions (regardless of date)
  static List<Transaction> getAllUnposted() {
    return _transactionsBoxInstance.values.where((transaction) {
      return transaction.status == TransactionStatus.unposted;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Mark transactions as paid
  static Future<void> markTransactionsAsPaid(List<String> transactionIds) async {
    final now = DateTime.now();
    for (var id in transactionIds) {
      final transaction = getTransaction(id);
      if (transaction != null) {
        final updatedTransaction = transaction.copyWith(
          isPaid: true,
          paidAt: now,
        );
        await updateTransaction(updatedTransaction);
      }
    }
  }

  // Clear all data (for testing)
  static Future<void> clearAll() async {
    await _transactionsBoxInstance.clear();
    await _paymentsBoxInstance.clear();
  }

  // Get transaction count
  static int getTransactionCount() {
    return _transactionsBoxInstance.length;
  }

  // ========== PAYMENT METHODS ==========

  // Add payment
  static Future<void> addPayment(Payment payment) async {
    await _paymentsBoxInstance.put(payment.id, payment);
  }

  // Get all payments
  static List<Payment> getAllPayments() {
    return _paymentsBoxInstance.values.toList()
      ..sort((a, b) => b.paidDate.compareTo(a.paidDate)); // Newest first
  }

  // Get payment by ID
  static Payment? getPayment(String id) {
    return _paymentsBoxInstance.get(id);
  }

  // Get last payment
  static Payment? getLastPayment() {
    final payments = getAllPayments();
    return payments.isEmpty ? null : payments.first;
  }

  // Get payments count
  static int getPaymentCount() {
    return _paymentsBoxInstance.length;
  }

  // Get total paid amount (all time)
  static double getTotalPaidAmount() {
    return _paymentsBoxInstance.values.fold(0.0, (sum, payment) => sum + payment.totalAmount);
  }

  // Get payments for a specific month
  static List<Payment> getPaymentsForMonth(int year, int month) {
    return _paymentsBoxInstance.values.where((payment) {
      return payment.cutoffStart.year == year && payment.cutoffStart.month == month;
    }).toList()
      ..sort((a, b) => b.paidDate.compareTo(a.paidDate));
  }
}