import '../../../domain/entities/transactions_entity.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.balance,
    required this.monthIncome,
    required this.monthExpense,
    required this.monthSavings,
    required this.todayExpense,
    required this.weekExpense,
    required this.monthExpenseTotal,
    required this.recentTransactions,
    required this.previousMonthBalanceChangePct,
    required this.savingsGoalPct,
  });

  // Saldo atual (receitas − despesas acumuladas).
  final double balance;

  // Receitas do mês corrente.
  final double monthIncome;

  // Despesas do mês corrente.
  final double monthExpense;

  // Economia do mês (receitas − despesas do mês).
  final double monthSavings;

  // Total de despesas registradas hoje.
  final double todayExpense;

  // Total de despesas dos últimos 7 dias.
  final double weekExpense;

  // Total de despesas do mês corrente (alias semântico).
  final double monthExpenseTotal;

  // Últimas transações para exibição na lista do dashboard (máx. 10).
  final List<TransactionEntity> recentTransactions;

  // Variação percentual do saldo em relação ao mês anterior.
  // Calculado como (saldoAtual − saldoMêsAnterior) / saldoMêsAnterior * 100.
  final double previousMonthBalanceChangePct;

  // Percentual da meta de economia atingida no mês (monthSavings / meta).
  final double savingsGoalPct;

  // Percentual de economia em relação à receita do mês.
  double get savingsRatePct =>
      monthIncome > 0 ? (monthSavings / monthIncome) * 100 : 0;

  static const empty = DashboardSummary(
    balance: 0,
    monthIncome: 0,
    monthExpense: 0,
    monthSavings: 0,
    todayExpense: 0,
    weekExpense: 0,
    monthExpenseTotal: 0,
    recentTransactions: [],
    previousMonthBalanceChangePct: 0,
    savingsGoalPct: 0,
  );
}
