class RecurringTransactionModel {
  const RecurringTransactionModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.dayOfMonth,
    required this.startDate,
    required this.active,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final String description;
  final int dayOfMonth;
  final DateTime startDate;
  final bool active;
  final DateTime? createdAt;

  factory RecurringTransactionModel.fromMap(Map<String, dynamic> map) {
    return RecurringTransactionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      categoryId: map['category_id'] as String,
      amount: _parseDouble(map['amount']),
      description: (map['description'] as String?) ?? '',
      dayOfMonth: map['day_of_month'] as int,
      startDate: DateTime.parse(map['start_date'] as String),
      active: map['active'] as bool? ?? true,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  RecurringTransactionModel copyWith({
    String? categoryId,
    double? amount,
    String? description,
    int? dayOfMonth,
    DateTime? startDate,
    bool? active,
  }) {
    return RecurringTransactionModel(
      id: id,
      userId: userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startDate: startDate ?? this.startDate,
      active: active ?? this.active,
      createdAt: createdAt,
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
