import '../../data/datasources/models/dashboard_summary.dart';
import '../repositories/transaction_repository.dart';

/// --- calcula e retorna o resumo financeiro do dashboard ---
class GetDashboardSummary {
  const GetDashboardSummary(this._repository);
  final TransactionRepository _repository;
  Future<DashboardSummary> call() => _repository.getDashboardSummary();
}
