import '../../domain/entities/transactions_entity.dart';

import '../../domain/repositories/transaction_repository.dart';
import '../datasources/models/dashboard_summary.dart';
import '../datasources/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._datasource);
  final TransactionLocalDatasource _datasource;

  @override
  Future<List<TransactionEntity>> getAll() => _datasource.getAll();

  @override
  Future<TransactionEntity?> getById(String id) => _datasource.getById(id);

  @override
  Future<void> save(TransactionEntity transaction) =>
      _datasource.save(TransactionModel.fromEntity(transaction));

  @override
  Future<void> delete(String id) => _datasource.delete(id);

  @override
  Future<DashboardSummary> getDashboardSummary() async {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month;

    // Receitas e despesas do mês
    final monthIncome = await _datasource.sumIncomeForMonth(year, month);
    final monthExpense = await _datasource.sumExpenseForMonth(year, month);
    final monthSavings = monthIncome - monthExpense;

    // Saldo atual total
    final balance = await _datasource.getBalance();

    // Gastos por período
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(const Duration(days: 6));

    final todayExpense = await _datasource.sumExpenseSince(todayStart);
    final weekExpense = await _datasource.sumExpenseSince(weekStart);

    // Variação em relação ao mês anterior
    final lastMonthBalance = await _datasource.getBalanceUpToEndOfLastMonth(
      year,
      month,
    );
    final previousMonthChangePct = lastMonthBalance != 0
        ? ((balance - lastMonthBalance) / lastMonthBalance.abs()) * 100
        : 0.0;

    // Percentual da meta de economia (meta fixa: 30% da receita)
    const savingsGoal = 0.30;
    final savingsGoalPct = monthIncome > 0
        ? (monthSavings / (monthIncome * savingsGoal)) * 100
        : 0.0;

    // Últimas 10 transações para a lista do dashboard
    final recent = await _datasource.getRecent(limit: 10);

    return DashboardSummary(
      balance: balance,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      monthSavings: monthSavings,
      todayExpense: todayExpense,
      weekExpense: weekExpense,
      monthExpenseTotal: monthExpense,
      recentTransactions: recent,
      previousMonthBalanceChangePct: previousMonthChangePct,
      savingsGoalPct: savingsGoalPct.clamp(0, 100),
    );
  }
}
