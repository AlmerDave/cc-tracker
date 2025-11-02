import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String merchant;

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final TransactionType type;

  @HiveField(5)
  final TransactionStatus status;

  @HiveField(6)
  final bool isPaid;

  @HiveField(7)
  final int? installmentCurrent;

  @HiveField(8)
  final int? installmentTotal;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final DateTime? paidAt;

  Transaction({
    required this.id,
    required this.date,
    required this.merchant,
    required this.amount,
    required this.type,
    required this.status,
    this.isPaid = false,
    this.installmentCurrent,
    this.installmentTotal,
    required this.createdAt,
    this.paidAt,
  });

  // Check if this is an installment transaction
  bool get isInstallment =>
      installmentCurrent != null && installmentTotal != null;

  // Get installment display text
  String get installmentText =>
      isInstallment ? '$installmentCurrent/$installmentTotal' : '';

  // Copy with method for updates
  Transaction copyWith({
    String? id,
    DateTime? date,
    String? merchant,
    double? amount,
    TransactionType? type,
    TransactionStatus? status,
    bool? isPaid,
    int? installmentCurrent,
    int? installmentTotal,
    DateTime? createdAt,
    DateTime? paidAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      date: date ?? this.date,
      merchant: merchant ?? this.merchant,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      status: status ?? this.status,
      isPaid: isPaid ?? this.isPaid,
      installmentCurrent: installmentCurrent ?? this.installmentCurrent,
      installmentTotal: installmentTotal ?? this.installmentTotal,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
    );
  }
}

@HiveType(typeId: 1)
enum TransactionType {
  @HiveField(0)
  charge,
  @HiveField(1)
  installment,
  @HiveField(2)
  payment,
}

@HiveType(typeId: 2)
enum TransactionStatus {
  @HiveField(0)
  posted,
  @HiveField(1)
  unposted,
}

// Extension to get display names
extension TransactionTypeExtension on TransactionType {
  String get displayName {
    switch (this) {
      case TransactionType.charge:
        return 'Charge';
      case TransactionType.installment:
        return 'Installment';
      case TransactionType.payment:
        return 'Payment';
    }
  }
}

extension TransactionStatusExtension on TransactionStatus {
  String get displayName {
    switch (this) {
      case TransactionStatus.posted:
        return 'Posted';
      case TransactionStatus.unposted:
        return 'Unposted';
    }
  }
}