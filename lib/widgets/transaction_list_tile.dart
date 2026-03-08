import 'package:flutter/material.dart';

import '../core/enums/transaction_type.dart';
import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    required this.categoryName,
  });

  final TransactionModel transaction;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome ? AppTheme.incomeBlue : AppTheme.expenseRed;

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: amountColor.withValues(alpha: 0.12),
        child: Icon(
          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
          color: amountColor,
        ),
      ),
      title: Text(
        transaction.description.isEmpty
            ? 'Sem descricao'
            : transaction.description,
      ),
      subtitle: Text(
        '$categoryName - ${AppFormatters.shortDate.format(transaction.date)}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${isIncome ? '+' : '-'} ${AppFormatters.currency.format(transaction.amount)}',
            style: TextStyle(color: amountColor, fontWeight: FontWeight.w700),
          ),
          if (!transaction.isPaid)
            Text(
              'Pendente',
              style: TextStyle(color: Colors.orange.shade700, fontSize: 11),
            ),
        ],
      ),
    );
  }
}
