import '../core/enums/transaction_type.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.accountId,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
    required this.isPaid,
    this.recurringTransactionId,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String categoryId;
  final String accountId;
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime date;
  final bool isPaid;
  final String? recurringTransactionId;
  final DateTime? createdAt;

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      categoryId: map['category_id'] as String,
      accountId: map['account_id'] as String,
      amount: _parseDouble(map['amount']),
      type: TransactionTypeX.fromValue(map['type'] as String),
      description: (map['description'] as String?) ?? '',
      date: DateTime.parse(map['date'] as String),
      isPaid: map['is_paid'] as bool? ?? true,
      recurringTransactionId: map['recurring_transaction_id'] as String?,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  TransactionModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    String? accountId,
    double? amount,
    TransactionType? type,
    String? description,
    DateTime? date,
    bool? isPaid,
    String? recurringTransactionId,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
      date: date ?? this.date,
      isPaid: isPaid ?? this.isPaid,
      recurringTransactionId:
          recurringTransactionId ?? this.recurringTransactionId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }
}
