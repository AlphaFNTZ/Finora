class CategorySliceEntity {
  const CategorySliceEntity({
    required this.categoryId,
    required this.categoryName,
    required this.colorHex,
    required this.total,
    required this.percentage, // 0.0 .. 1.0
  });

  final String categoryId;
  final String categoryName;
  final String colorHex;
  final double total;
  final double percentage;
}

class MonthBarEntity {
  const MonthBarEntity({
    required this.monthLabel, // ex: 'Mar'
    required this.year,
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
  });

  final String monthLabel;
  final int year;
  final int month;
  final double totalIncome;
  final double totalExpense;

  double normalizedIncome(double maxValue) =>
      maxValue == 0 ? 0 : (totalIncome / maxValue).clamp(0.0, 1.0);

  double normalizedExpense(double maxValue) =>
      maxValue == 0 ? 0 : (totalExpense / maxValue).clamp(0.0, 1.0);
}

// --- sumario de receitas x despesas ---
class IncomeExpenseSummaryEntity {
  const IncomeExpenseSummaryEntity({
    required this.totalIncome,
    required this.totalExpense,
  });

  final double totalIncome;
  final double totalExpense;

  double get total => totalIncome + totalExpense;

  double get incomePercentage => total == 0 ? 0.5 : totalIncome / total;
  double get expensePercentage => total == 0 ? 0.5 : totalExpense / total;
}

// --- sumario geral ---
class ReportsSummaryEntity {
  const ReportsSummaryEntity({
    required this.categorySlices,
    required this.monthBars,
    required this.incomeExpense,
    required this.periodStart,
    required this.periodEnd,
  });

  final List<CategorySliceEntity> categorySlices;
  final List<MonthBarEntity> monthBars;
  final IncomeExpenseSummaryEntity incomeExpense;
  final DateTime periodStart;
  final DateTime periodEnd;

  double get maxBarValue {
    if (monthBars.isEmpty) return 1;
    return monthBars
        .map(
          (b) =>
              b.totalIncome > b.totalExpense ? b.totalIncome : b.totalExpense,
        )
        .reduce((a, b) => a > b ? a : b);
  }
}
