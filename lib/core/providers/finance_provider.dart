import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/enums/transaction_type.dart';
import '../../models/account_model.dart';
import '../../models/category_model.dart';
import '../../models/dashboard_summary.dart';
import '../../models/recurring_due_item.dart';
import '../../models/recurring_transaction_model.dart';
import '../../models/transaction_model.dart';
import '../../repositories/account_repository.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/dashboard_repository.dart';
import '../../repositories/recurring_repository.dart';
import '../../repositories/transaction_repository.dart';

class FinanceProvider extends ChangeNotifier {
  FinanceProvider({
    required AccountRepository accountRepository,
    required CategoryRepository categoryRepository,
    required TransactionRepository transactionRepository,
    required RecurringRepository recurringRepository,
    required DashboardRepository dashboardRepository,
  }) : _accountRepository = accountRepository,
       _categoryRepository = categoryRepository,
       _transactionRepository = transactionRepository,
       _recurringRepository = recurringRepository,
       _dashboardRepository = dashboardRepository;

  final AccountRepository _accountRepository;
  final CategoryRepository _categoryRepository;
  final TransactionRepository _transactionRepository;
  final RecurringRepository _recurringRepository;
  final DashboardRepository _dashboardRepository;

  String? _userId;
  bool _isLoading = false;
  String? _errorMessage;

  List<AccountModel> _accounts = const [];
  List<CategoryModel> _categories = const [];
  List<TransactionModel> _transactions = const [];
  List<RecurringTransactionModel> _recurringTransactions = const [];
  List<RecurringDueItem> _pendingItems = const [];
  DashboardSummary _summary = DashboardSummary.empty;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<AccountModel> get accounts => _accounts;

  List<CategoryModel> get categories => _categories;

  List<TransactionModel> get transactions => _transactions;

  List<RecurringTransactionModel> get recurringTransactions =>
      _recurringTransactions;

  List<RecurringDueItem> get pendingItems => _pendingItems;

  DashboardSummary get summary => _summary;

  List<TransactionModel> get latestTransactions {
    final list = [..._transactions]..sort((a, b) => b.date.compareTo(a.date));
    return list.take(5).toList();
  }

  void bindUser(String? userId) {
    if (_userId == userId) {
      return;
    }

    _userId = userId;

    if (_userId == null) {
      _clearState();
      return;
    }

    unawaited(refreshData());
  }

  Future<void> refreshData() async {
    if (_userId == null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final accountsFuture = _accountRepository.fetchAccounts(_userId!);
      final categoriesFuture = _categoryRepository.fetchCategories();
      final transactionsFuture = _transactionRepository.fetchTransactions(
        _userId!,
      );
      final recurringFuture = _recurringRepository.fetchRecurringTransactions(
        _userId!,
      );

      _accounts = await accountsFuture;
      _categories = await categoriesFuture;
      _transactions = await transactionsFuture;
      _recurringTransactions = await recurringFuture;

      _pendingItems = _recurringRepository.buildPendingItems(
        recurringTransactions: _recurringTransactions,
        transactions: _transactions,
      );

      _summary = _dashboardRepository.buildSummary(
        accounts: _accounts,
        categories: _categories,
        transactions: _transactions,
      );
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction({
    required String categoryId,
    required String accountId,
    required double amount,
    required TransactionType type,
    required String description,
    required DateTime date,
    required bool isPaid,
    String? recurringTransactionId,
  }) async {
    if (_userId == null) {
      return;
    }

    await _transactionRepository.createTransaction(
      userId: _userId!,
      categoryId: categoryId,
      accountId: accountId,
      amount: amount,
      type: type,
      description: description,
      date: date,
      isPaid: isPaid,
      recurringTransactionId: recurringTransactionId,
    );

    await refreshData();
  }

  Future<void> addRecurring({
    required String categoryId,
    required double amount,
    required String description,
    required int dayOfMonth,
    required DateTime startDate,
    required bool active,
  }) async {
    if (_userId == null) {
      return;
    }

    await _recurringRepository.createRecurring(
      userId: _userId!,
      categoryId: categoryId,
      amount: amount,
      description: description,
      dayOfMonth: dayOfMonth,
      startDate: startDate,
      active: active,
    );

    await refreshData();
  }

  Future<void> updateRecurring(RecurringTransactionModel recurring) async {
    await _recurringRepository.updateRecurring(recurring);
    await refreshData();
  }

  Future<void> deleteRecurring(String recurringId) async {
    await _recurringRepository.deleteRecurring(recurringId);
    await refreshData();
  }

  Future<void> markPendingAsPaid(RecurringDueItem item) async {
    if (_accounts.isEmpty) {
      throw StateError('Nenhuma conta encontrada para registrar o pagamento.');
    }
    final account = _accounts.first;

    // Persisting payment as a normal expense transaction keeps reports consistent.
    await addTransaction(
      categoryId: item.recurring.categoryId,
      accountId: account.id,
      amount: item.recurring.amount,
      type: TransactionType.expense,
      description: item.recurring.description,
      date: item.dueDate,
      isPaid: true,
      recurringTransactionId: item.recurring.id,
    );
  }

  List<DateTime> projectedMonths(
    RecurringTransactionModel recurring, {
    int monthsAhead = 4,
  }) {
    return _recurringRepository.projectFutureMonths(
      recurring,
      monthsAhead: monthsAhead,
    );
  }

  CategoryModel? categoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }

    return null;
  }

  void _clearState() {
    _accounts = const [];
    _categories = const [];
    _transactions = const [];
    _recurringTransactions = const [];
    _pendingItems = const [];
    _summary = DashboardSummary.empty;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }
}
