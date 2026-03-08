import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/finance_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/category_spending_chart.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_list_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () => context.read<FinanceProvider>().refreshData(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, financeProvider, _) {
          if (!financeProvider.isLoading &&
              financeProvider.accounts.isEmpty &&
              financeProvider.categories.isEmpty &&
              financeProvider.transactions.isEmpty &&
              financeProvider.errorMessage == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<FinanceProvider>().refreshData();
            });
          }

          if (financeProvider.isLoading &&
              financeProvider.accounts.isEmpty &&
              financeProvider.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final summary = financeProvider.summary;

          return RefreshIndicator(
            onRefresh: financeProvider.refreshData,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (financeProvider.errorMessage != null)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        financeProvider.errorMessage!,
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ),
                  ),
                SummaryCard(
                  title: 'Saldo atual',
                  amount: summary.currentBalance,
                  color: Colors.black87,
                  icon: Icons.account_balance_wallet,
                ),
                const SizedBox(height: 10),
                SummaryCard(
                  title: 'Receitas do mes',
                  amount: summary.monthIncome,
                  color: AppTheme.incomeBlue,
                  icon: Icons.arrow_downward,
                ),
                const SizedBox(height: 10),
                SummaryCard(
                  title: 'Despesas do mes',
                  amount: summary.monthExpense,
                  color: AppTheme.expenseRed,
                  icon: Icons.arrow_upward,
                ),
                const SizedBox(height: 10),
                CategorySpendingChart(data: summary.categoryExpenseTotals),
                const SizedBox(height: 10),
                Text(
                  'Ultimas transacoes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (financeProvider.latestTransactions.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long,
                    title: 'Nenhuma transacao encontrada',
                    subtitle: 'Cadastre uma receita ou despesa para comecar.',
                  )
                else
                  Card(
                    child: Column(
                      children: financeProvider.latestTransactions.map((
                        transaction,
                      ) {
                        final categoryName =
                            financeProvider
                                .categoryById(transaction.categoryId)
                                ?.name ??
                            'Sem categoria';

                        return TransactionListTile(
                          transaction: transaction,
                          categoryName: categoryName,
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
