import 'recurring_transaction_model.dart';

class RecurringDueItem {
  const RecurringDueItem({
    required this.recurring,
    required this.dueDate,
    this.isPaid = false,
    this.transactionId,
  });

  final RecurringTransactionModel recurring;
  final DateTime dueDate;
  final bool isPaid;
  final String? transactionId;

  String get key => '${recurring.id}:${dueDate.year}-${dueDate.month}';
}
