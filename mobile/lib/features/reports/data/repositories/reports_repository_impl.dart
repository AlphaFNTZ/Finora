import '../../domain/entities/reports_entities.dart';
import '../../domain/repositories/i_reports_repository.dart';
import '../datasources/reports_local_datasource.dart';

class ReportsRepositoryImpl implements IReportsRepository {
  const ReportsRepositoryImpl(this._datasource);

  final ReportsLocalDatasource _datasource;

  @override
  Future<ReportsSummaryEntity> getSummary({
    required DateTime from,
    required DateTime to,
  }) async {
    final fromStr = from.toIso8601String();
    final toStr = to.toIso8601String();

    // executa as 3 queries em paralelo (aparentemente para melhor performance)
    final results = await Future.wait([
      _datasource.getCategoryTotals(from: fromStr, to: toStr),
      _datasource.getMonthlyTotals(from: fromStr, to: toStr),
      _datasource.getIncomeExpenseTotals(from: fromStr, to: toStr),
    ]);

    final categoryRows = results[0] as List<Map<String, dynamic>>;
    final monthRows = results[1] as List<Map<String, dynamic>>;
    final summaryRow = results[2] as Map<String, dynamic>;

    return ReportsSummaryEntity(
      categorySlices: _buildSlices(categoryRows),
      monthBars: _buildBars(monthRows),
      incomeExpense: _buildSummary(summaryRow),
      periodStart: from,
      periodEnd: to,
    );
  }

  // --- builders ---
  List<CategorySliceEntity> _buildSlices(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return [];

    final grandTotal = rows.fold<double>(
      0,
      (sum, row) => sum + (row['total'] as num).toDouble(),
    );

    return rows.map((row) {
      final total = (row['total'] as num).toDouble();
      return CategorySliceEntity(
        categoryId: row['category_id'] as String,
        categoryName: row['category_name'] as String,
        colorHex: row['color'] as String,
        total: total,
        percentage: grandTotal == 0 ? 0 : total / grandTotal,
      );
    }).toList();
  }

  List<MonthBarEntity> _buildBars(List<Map<String, dynamic>> rows) {
    return rows.map((row) {
      final monthStr = row['month'] as String; // 'YYYY-MM'
      final parts = monthStr.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);

      return MonthBarEntity(
        monthLabel: _monthLabel(month),
        year: year,
        month: month,
        totalIncome: (row['total_income'] as num? ?? 0).toDouble(),
        totalExpense: (row['total_expense'] as num? ?? 0).toDouble(),
      );
    }).toList();
  }

  IncomeExpenseSummaryEntity _buildSummary(Map<String, dynamic> row) {
    return IncomeExpenseSummaryEntity(
      totalIncome: (row['total_income'] as num? ?? 0).toDouble(),
      totalExpense: (row['total_expense'] as num? ?? 0).toDouble(),
    );
  }

  String _monthLabel(int month) => const [
    '',
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ][month];
}
