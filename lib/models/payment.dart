import 'package:hive/hive.dart';

part 'payment.g.dart';

@HiveType(typeId: 3)
class Payment extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime cutoffStart;

  @HiveField(2)
  final DateTime cutoffEnd;

  @HiveField(3)
  final double totalAmount;

  @HiveField(4)
  final List<String> transactionIds; // IDs of paid transactions

  @HiveField(5)
  final DateTime paidDate;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final int transactionCount;

  @HiveField(8)
  final double postedAmount;

  @HiveField(9)
  final double unpostedAmount;

  Payment({
    required this.id,
    required this.cutoffStart,
    required this.cutoffEnd,
    required this.totalAmount,
    required this.transactionIds,
    required this.paidDate,
    required this.createdAt,
    required this.transactionCount,
    required this.postedAmount,
    required this.unpostedAmount,
  });

  // Get cutoff period string
  String get cutoffPeriod {
    final monthNames = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    return '${monthNames[cutoffStart.month]} ${cutoffStart.day}-${cutoffEnd.day}, ${cutoffStart.year}';
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cutoffStart': cutoffStart.toIso8601String(),
      'cutoffEnd': cutoffEnd.toIso8601String(),
      'totalAmount': totalAmount,
      'transactionIds': transactionIds,
      'paidDate': paidDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'transactionCount': transactionCount,
      'postedAmount': postedAmount,
      'unpostedAmount': unpostedAmount,
    };
  }

  // Create from Map
  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      cutoffStart: DateTime.parse(map['cutoffStart']),
      cutoffEnd: DateTime.parse(map['cutoffEnd']),
      totalAmount: map['totalAmount'],
      transactionIds: List<String>.from(map['transactionIds']),
      paidDate: DateTime.parse(map['paidDate']),
      createdAt: DateTime.parse(map['createdAt']),
      transactionCount: map['transactionCount'],
      postedAmount: map['postedAmount'],
      unpostedAmount: map['unpostedAmount'],
    );
  }
}