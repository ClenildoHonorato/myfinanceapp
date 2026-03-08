import '../core/enums/transaction_type.dart';
import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/dashboard_summary.dart';
import '../models/transaction_model.dart';

class DashboardRepository {
  DashboardSummary buildSummary({
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
    required List<TransactionModel> transactions,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();

    final categoryById = {
      for (final category in categories) category.id: category,
    };

    var monthIncome = 0.0;
    var monthExpense = 0.0;
    final categoryExpenseTotals = <String, double>{};

    for (final transaction in transactions) {
      final sameMonth =
          transaction.date.month == now.month &&
          transaction.date.year == now.year;

      if (!sameMonth || !transaction.isPaid) {
        continue;
      }

      if (transaction.type == TransactionType.income) {
        monthIncome += transaction.amount;
        continue;
      }

      monthExpense += transaction.amount;
      final category = categoryById[transaction.categoryId];
      final categoryName = category?.name ?? 'Sem categoria';
      categoryExpenseTotals[categoryName] =
          (categoryExpenseTotals[categoryName] ?? 0) + transaction.amount;
    }

    final currentBalance = accounts.fold<double>(
      0,
      (partial, account) => partial + account.balance,
    );

    return DashboardSummary(
      currentBalance: currentBalance,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      categoryExpenseTotals: categoryExpenseTotals,
    );
  }
}
