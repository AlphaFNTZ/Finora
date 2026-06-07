import '../entities/transactions_entity.dart';
import '../repositories/transaction_repository.dart';

/// --- retorna todas as transações do repositório ---
class GetTransactions {
  const GetTransactions(this._repository);
  final TransactionRepository _repository;
  Future<List<TransactionEntity>> call() => _repository.getAll();
}
