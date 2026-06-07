import '../../data/datasources/models/dashboard_summary.dart';
import '../entities/transactions_entity.dart';

abstract interface class TransactionRepository {
  Future<List<TransactionEntity>> getAll();
  Future<TransactionEntity?> getById(String id);
  Future<void> save(TransactionEntity transaction);
  Future<void> delete(String id);
  Future<DashboardSummary> getDashboardSummary();
}
