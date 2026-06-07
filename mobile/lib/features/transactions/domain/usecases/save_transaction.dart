import '../entities/transactions_entity.dart';
import '../repositories/transaction_repository.dart';

// --- persiste (cria ou atualiza) uma transação ---
class SaveTransaction {
  const SaveTransaction(this._repository);
  final TransactionRepository _repository;
  Future<void> call(TransactionEntity transaction) =>
      _repository.save(transaction);
}
