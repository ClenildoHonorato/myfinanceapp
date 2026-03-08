import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../models/recurring_due_item.dart';
import '../../widgets/empty_state.dart';

class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendencias'),
        actions: [
          IconButton(
            onPressed: () => context.read<FinanceProvider>().refreshData(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, financeProvider, _) {
          if (financeProvider.isLoading &&
              financeProvider.pendingItems.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (financeProvider.pendingItems.isEmpty) {
            return const EmptyState(
              icon: Icons.check_circle_outline,
              title: 'Sem pendencias',
              subtitle: 'As despesas recorrentes deste periodo estao em dia.',
            );
          }

          return RefreshIndicator(
            onRefresh: financeProvider.refreshData,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
              itemCount: financeProvider.pendingItems.length,
              itemBuilder: (context, index) {
                final pendingItem = financeProvider.pendingItems[index];
                final categoryName =
                    financeProvider
                        .categoryById(pendingItem.recurring.categoryId)
                        ?.name ??
                    'Sem categoria';

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pendingItem.recurring.description,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppFormatters.currency.format(pendingItem.recurring.amount)} - $categoryName',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Vencimento: ${AppFormatters.shortDate.format(pendingItem.dueDate)}',
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _markAsPaid(context, pendingItem.key),
                            icon: const Icon(Icons.check),
                            label: const Text('Marcar como paga'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _markAsPaid(BuildContext context, String pendingKey) async {
    final financeProvider = context.read<FinanceProvider>();
    RecurringDueItem? pendingItem;
    for (final item in financeProvider.pendingItems) {
      if (item.key == pendingKey) {
        pendingItem = item;
        break;
      }
    }

    if (pendingItem == null) {
      return;
    }

    try {
      await financeProvider.markPendingAsPaid(pendingItem);
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Despesa marcada como paga.')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }
}
