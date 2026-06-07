import '../repositories/transaction_repository.dart';

// --- remove uma transação pelo id ---
class DeleteTransaction {
  const DeleteTransaction(this._repository);
  final TransactionRepository _repository;
  Future<void> call(String id) => _repository.delete(id);
}
