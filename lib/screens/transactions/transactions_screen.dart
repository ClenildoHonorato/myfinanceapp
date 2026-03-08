import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/enums/transaction_type.dart';
import '../../core/providers/finance_provider.dart';
import '../../models/account_model.dart';
import '../../models/category_model.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_list_tile.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacoes'),
        actions: [
          IconButton(
            onPressed: () => context.read<FinanceProvider>().refreshData(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'transactions-fab',
        onPressed: () => _openAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova transacao'),
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, financeProvider, _) {
          if (financeProvider.transactions.isEmpty &&
              financeProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (financeProvider.transactions.isEmpty) {
            return const EmptyState(
              icon: Icons.swap_horiz,
              title: 'Sem transacoes',
              subtitle:
                  'Toque em "Nova transacao" para adicionar uma receita ou despesa.',
            );
          }

          return RefreshIndicator(
            onRefresh: financeProvider.refreshData,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 96),
              itemCount: financeProvider.transactions.length,
              itemBuilder: (context, index) {
                final transaction = financeProvider.transactions[index];
                final categoryName =
                    financeProvider
                        .categoryById(transaction.categoryId)
                        ?.name ??
                    'Sem categoria';

                return Card(
                  child: TransactionListTile(
                    transaction: transaction,
                    categoryName: categoryName,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddDialog(BuildContext context) async {
    final financeProvider = context.read<FinanceProvider>();

    if (financeProvider.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nenhuma conta disponivel. Verifique a configuracao no Supabase.',
          ),
        ),
      );
      return;
    }

    if (financeProvider.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nenhuma categoria cadastrada.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _AddTransactionSheet(),
    );
  }
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String? _selectedCategoryId;
  String? _selectedAccountId;
  DateTime _selectedDate = DateTime.now();
  bool _isPaid = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final financeProvider = context.read<FinanceProvider>();
    _selectedAccountId = financeProvider.accounts.first.id;
    final filteredCategories = _filteredCategories(financeProvider.categories);
    _selectedCategoryId = filteredCategories.isEmpty
        ? null
        : filteredCategories.first.id;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  List<CategoryModel> _filteredCategories(List<CategoryModel> categories) {
    return categories.where((category) => category.type == _type).toList();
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

    if (_selectedCategoryId == null || _selectedAccountId == null) {
      _showMessage('Selecione categoria e conta.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await context.read<FinanceProvider>().addTransaction(
        categoryId: _selectedCategoryId!,
        accountId: _selectedAccountId!,
        amount: amount,
        type: _type,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        isPaid: _type == TransactionType.income ? true : _isPaid,
      );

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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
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
    final accounts = financeProvider.accounts;
    final categories = _filteredCategories(financeProvider.categories);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Nova transacao',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TransactionType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: TransactionType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.labelPtBr),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _type = value;
                    final nextCategories = _filteredCategories(
                      financeProvider.categories,
                    );
                    _selectedCategoryId = nextCategories.isEmpty
                        ? null
                        : nextCategories.first.id;
                  });
                },
              ),
              const SizedBox(height: 10),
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
              DropdownButtonFormField<String>(
                initialValue: _selectedAccountId,
                decoration: const InputDecoration(labelText: 'Conta'),
                items: accounts
                    .map(
                      (AccountModel account) => DropdownMenuItem(
                        value: account.id,
                        child: Text(account.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedAccountId = value),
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
                decoration: const InputDecoration(labelText: 'Valor'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Informe um valor';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data'),
                subtitle: Text(
                  '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                ),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Alterar'),
                ),
              ),
              if (_type == TransactionType.expense)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Despesa paga'),
                  subtitle: const Text(
                    'So despesas pagas entram no calculo mensal.',
                  ),
                  value: _isPaid,
                  onChanged: (value) => setState(() => _isPaid = value),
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
                      : const Text('Salvar transacao'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
