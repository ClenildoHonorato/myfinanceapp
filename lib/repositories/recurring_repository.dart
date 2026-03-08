import '../core/enums/transaction_type.dart';
import '../models/recurring_due_item.dart';
import '../models/recurring_transaction_model.dart';
import '../models/transaction_model.dart';
import '../services/supabase_service.dart';

class RecurringRepository {
  Future<List<RecurringTransactionModel>> fetchRecurringTransactions(
    String userId,
  ) async {
    final response = await SupabaseService.client
        .from('recurring_transactions')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response
        .map<RecurringTransactionModel>(
          (item) => RecurringTransactionModel.fromMap(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<void> createRecurring({
    required String userId,
    required String categoryId,
    required double amount,
    required String description,
    required int dayOfMonth,
    required DateTime startDate,
    required bool active,
  }) async {
    await SupabaseService.client.from('recurring_transactions').insert({
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'day_of_month': dayOfMonth,
      'start_date': _dateOnly(startDate),
      'active': active,
    });
  }

  Future<void> updateRecurring(RecurringTransactionModel recurring) async {
    await SupabaseService.client
        .from('recurring_transactions')
        .update({
          'category_id': recurring.categoryId,
          'amount': recurring.amount,
          'description': recurring.description,
          'day_of_month': recurring.dayOfMonth,
          'start_date': _dateOnly(recurring.startDate),
          'active': recurring.active,
        })
        .eq('id', recurring.id);
  }

  Future<void> deleteRecurring(String recurringId) async {
    await SupabaseService.client
        .from('recurring_transactions')
        .delete()
        .eq('id', recurringId);
  }

  List<DateTime> projectFutureMonths(
    RecurringTransactionModel recurring, {
    int monthsAhead = 3,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final startMonth = DateTime(
      recurring.startDate.year,
      recurring.startDate.month,
    );
    var cursor = DateTime(now.year, now.month);

    if (cursor.isBefore(startMonth)) {
      cursor = startMonth;
    }

    return List<DateTime>.generate(monthsAhead, (index) {
      final month = DateTime(cursor.year, cursor.month + index);
      return _dueDate(month.year, month.month, recurring.dayOfMonth);
    });
  }

  List<RecurringDueItem> buildPendingItems({
    required List<RecurringTransactionModel> recurringTransactions,
    required List<TransactionModel> transactions,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final paidByRecurringMonth = <String>{
      for (final transaction in transactions)
        if (transaction.recurringTransactionId != null &&
            transaction.isPaid &&
            transaction.type == TransactionType.expense)
          '${transaction.recurringTransactionId}:${transaction.date.year}-${transaction.date.month}',
    };

    final pending = <RecurringDueItem>[];

    // Generate due items month by month and keep only unpaid occurrences.
    for (final recurring in recurringTransactions.where(
      (item) => item.active,
    )) {
      var monthCursor = DateTime(
        recurring.startDate.year,
        recurring.startDate.month,
        1,
      );
      final endMonth = DateTime(today.year, today.month, 1);

      while (!monthCursor.isAfter(endMonth)) {
        final dueDate = _dueDate(
          monthCursor.year,
          monthCursor.month,
          recurring.dayOfMonth,
        );

        if (!dueDate.isAfter(today)) {
          final key = '${recurring.id}:${dueDate.year}-${dueDate.month}';
          if (!paidByRecurringMonth.contains(key)) {
            pending.add(
              RecurringDueItem(recurring: recurring, dueDate: dueDate),
            );
          }
        }

        monthCursor = DateTime(monthCursor.year, monthCursor.month + 1, 1);
      }
    }

    pending.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return pending;
  }

  DateTime _dueDate(int year, int month, int dayOfMonth) {
    final lastDay = _lastDayOfMonth(year, month);
    final safeDay = dayOfMonth.clamp(1, lastDay);
    return DateTime(year, month, safeDay);
  }

  int _lastDayOfMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _dateOnly(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
