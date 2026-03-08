import '../core/enums/transaction_type.dart';
import '../models/transaction_model.dart';
import '../services/supabase_service.dart';

class TransactionRepository {
  Future<List<TransactionModel>> fetchTransactions(String userId) async {
    final response = await SupabaseService.client
        .from('transactions')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);

    return response
        .map<TransactionModel>(
          (item) => TransactionModel.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<void> createTransaction({
    required String userId,
    required String categoryId,
    required String accountId,
    required double amount,
    required TransactionType type,
    required String description,
    required DateTime date,
    required bool isPaid,
    String? recurringTransactionId,
  }) async {
    await SupabaseService.client.from('transactions').insert({
      'user_id': userId,
      'category_id': categoryId,
      'account_id': accountId,
      'amount': amount,
      'type': type.value,
      'description': description,
      'date': _dateOnly(date),
      'is_paid': isPaid,
      'recurring_transaction_id': recurringTransactionId,
    });
  }

  String _dateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
