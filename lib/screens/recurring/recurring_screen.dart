import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/enums/transaction_type.dart';
import '../../core/providers/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../models/recurring_transaction_model.dart';
import '../../widgets/empty_state.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recorrentes'),
        actions: [
          IconButton(
            onPressed: () => context.read<FinanceProvider>().refreshData(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'recurring-fab',
        onPressed: () => _openRecurringForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova recorrente'),
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, financeProvider, _) {
          if (financeProvider.isLoading &&
              financeProvider.recurringTransactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (financeProvider.recurringTransactions.isEmpty) {
            return const EmptyState(
              icon: Icons.repeat,
              title: 'Sem despesas recorrentes',
              subtitle:
                  'Cadastre assinaturas, contas fixas e outras recorrencias.',
            );
          }

          return RefreshIndicator(
            onRefresh: financeProvider.refreshData,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: financeProvider.recurringTransactions.length,
              itemBuilder: (context, index) {
                final recurring = financeProvider.recurringTransactions[index];
                final categoryName =
                    financeProvider.categoryById(recurring.categoryId)?.name ??
                    'Sem categoria';
                final futureMonths = financeProvider.projectedMonths(
                  recurring,
                  monthsAhead: 4,
                );

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                recurring.description,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await _openRecurringForm(
                                    context,
                                    recurring: recurring,
                                  );
                                  return;
                                }

                                if (value == 'delete') {
                                  await _deleteRecurring(context, recurring);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Editar'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Remover'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppFormatters.currency.format(recurring.amount)} - Dia ${recurring.dayOfMonth} - $categoryName',
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: futureMonths
                              .map(
                                (date) => Chip(
                                  label: Text(
                                    AppFormatters.monthYear.format(date),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recurring.active
                              ? 'Status: Ativa'
                              : 'Status: Inativa',
                          style: TextStyle(
                            color: recurring.active
                                ? Colors.green.shade700
                                : Colors.grey.shade700,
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

  Future<void> _openRecurringForm(
    BuildContext context, {
    RecurringTransactionModel? recurring,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RecurringFormSheet(recurring: recurring),
    );
  }

  Future<void> _deleteRecurring(
    BuildContext context,
    RecurringTransactionModel recurring,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Remover recorrencia'),
          content: Text('Deseja remover "${recurring.description}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Remover'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await context.read<FinanceProvider>().deleteRecurring(recurring.id);
  }
}

class _RecurringFormSheet extends StatefulWidget {
  const _RecurringFormSheet({this.recurring});

  final RecurringTransactionModel? recurring;

  @override
  State<_RecurringFormSheet> createState() => _RecurringFormSheetState();
}

class _RecurringFormSheetState extends State<_RecurringFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  String? _selectedCategoryId;
  int _dayOfMonth = DateTime.now().day;
  DateTime _startDate = DateTime.now();
  bool _active = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final financeProvider = context.read<FinanceProvider>();
    final expenseCategories = financeProvider.categories
        .where((category) => category.type == TransactionType.expense)
        .toList();

    if (widget.recurring != null) {
      final recurring = widget.recurring!;
      _descriptionController.text = recurring.description;
      _amountController.text = recurring.amount.toStringAsFixed(2);
      _selectedCategoryId = recurring.categoryId;
      _dayOfMonth = recurring.dayOfMonth;
      _startDate = recurring.startDate;
      _active = recurring.active;
      return;
    }

    _selectedCategoryId = expenseCategories.isEmpty
        ? null
        : expenseCategories.first.id;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = _parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      _showMessage('Informe um valor valido.');
      return;
    }

    if (_selectedCategoryId == null) {
      _showMessage('Selecione uma categoria.');
      return;
    }

    setState(() => _isSubmitting = true);

    final financeProvider = context.read<FinanceProvider>();
    try {
      if (widget.recurring == null) {
        await financeProvider.addRecurring(
          categoryId: _selectedCategoryId!,
          amount: amount,
          description: _descriptionController.text.trim(),
          dayOfMonth: _dayOfMonth,
          startDate: _startDate,
          active: _active,
        );
      } else {
        await financeProvider.updateRecurring(
          widget.recurring!.copyWith(
            categoryId: _selectedCategoryId,
            amount: amount,
            description: _descriptionController.text.trim(),
            dayOfMonth: _dayOfMonth,
            startDate: _startDate,
            active: _active,
          ),
        );
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop();
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  double? _parseAmount(String value) {
    final cleaned = value.trim().replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final financeProvider = context.watch<FinanceProvider>();
    final categories = financeProvider.categories
        .where((category) => category.type == TransactionType.expense)
        .toList();

    if (categories.isNotEmpty &&
        (_selectedCategoryId == null ||
            categories.every(
              (category) => category.id != _selectedCategoryId,
            ))) {
      _selectedCategoryId = categories.first.id;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.recurring == null
                    ? 'Nova despesa recorrente'
                    : 'Editar recorrencia',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: categories.isEmpty
                    ? null
                    : (value) => setState(() => _selectedCategoryId = value),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descricao'),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Informe uma descricao';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Valor mensal'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Informe o valor';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: _dayOfMonth,
                decoration: const InputDecoration(labelText: 'Dia do mes'),
                items: List.generate(28, (index) => index + 1)
                    .map(
                      (day) =>
                          DropdownMenuItem(value: day, child: Text('$day')),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _dayOfMonth = value);
                  }
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Inicio da recorrencia'),
                subtitle: Text(
                  '${_startDate.day.toString().padLeft(2, '0')}/${_startDate.month.toString().padLeft(2, '0')}/${_startDate.year}',
                ),
                trailing: TextButton(
                  onPressed: _pickStartDate,
                  child: const Text('Alterar'),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recorrencia ativa'),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _save,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar recorrencia'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
