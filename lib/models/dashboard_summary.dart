class DashboardSummary {
  const DashboardSummary({
    required this.currentBalance,
    required this.monthIncome,
    required this.monthExpense,
    required this.categoryExpenseTotals,
  });

  final double currentBalance;
  final double monthIncome;
  final double monthExpense;
  final Map<String, double> categoryExpenseTotals;

  static const DashboardSummary empty = DashboardSummary(
    currentBalance: 0,
    monthIncome: 0,
    monthExpense: 0,
    categoryExpenseTotals: {},
  );
}
