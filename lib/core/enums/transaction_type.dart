enum TransactionType { income, expense }

extension TransactionTypeX on TransactionType {
  String get value => name;

  String get labelPtBr =>
      this == TransactionType.income ? 'Receita' : 'Despesa';

  bool get isExpense => this == TransactionType.expense;

  bool get isIncome => this == TransactionType.income;

  static TransactionType fromValue(String value) {
    switch (value) {
      case 'income':
        return TransactionType.income;
      case 'expense':
      default:
        return TransactionType.expense;
    }
  }
}
