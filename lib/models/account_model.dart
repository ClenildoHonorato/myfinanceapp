class AccountModel {
  const AccountModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.balance,
  });

  final String id;
  final String userId;
  final String name;
  final double balance;

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      balance: _parseDouble(map['balance']),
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
