import 'package:flutter/foundation.dart';

import '../../data/datasources/models/dashboard_summary.dart';
import '../../domain/entities/transactions_entity.dart';
import '../../domain/usecases/delete_transaction.dart';
import '../../domain/usecases/get_dashboard_summary.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/save_transaction.dart';

//TODO: Retirar esse enum de dentro do controller
enum TransactionStatus { idle, loading, saving, error }

class TransactionController extends ChangeNotifier {
  TransactionController({
    required GetTransactions getTransactions,
    required SaveTransaction saveTransaction,
    required DeleteTransaction deleteTransaction,
    required GetDashboardSummary getDashboardSummary,
  }) : _getTransactions = getTransactions,
       _saveTransaction = saveTransaction,
       _deleteTransaction = deleteTransaction,
       _getDashboardSummary = getDashboardSummary;

  final GetTransactions _getTransactions;
  final SaveTransaction _saveTransaction;
  final DeleteTransaction _deleteTransaction;
  final GetDashboardSummary _getDashboardSummary;

  List<TransactionEntity> _transactions = [];
  List<TransactionEntity> get transactions => _transactions;

  DashboardSummary _summary = DashboardSummary.empty;
  DashboardSummary get summary => _summary;

  TransactionStatus _status = TransactionStatus.idle;
  TransactionStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == TransactionStatus.loading;
  bool get isSaving => _status == TransactionStatus.saving;
  bool get hasError => _status == TransactionStatus.error;

  // --- carrega todas as transações e o resumo do dashboard em paralelo ---
  Future<void> load() async {
    _setStatus(TransactionStatus.loading);
    try {
      final results = await Future.wait([
        _getTransactions(),
        _getDashboardSummary(),
      ]);
      _transactions = results[0] as List<TransactionEntity>;
      _summary = results[1] as DashboardSummary;
      _setStatus(TransactionStatus.idle);
    } catch (e, st) {
      _setError('Erro ao carregar dados: $e');
      debugPrint('TransactionController.load error: $e\n$st');
    }
  }

  // --- persiste uma nova transação e recarrega o estado ---
  Future<void> save(TransactionEntity transaction) async {
    _setStatus(TransactionStatus.saving);
    try {
      await _saveTransaction(transaction);
      await load();
    } catch (e, st) {
      _setError('Erro ao salvar transação: $e');
      debugPrint('TransactionController.save error: $e\n$st');
    }
  }

  // --- remove uma transação pelo id e recarrega o estado ---
  Future<void> delete(String id) async {
    _setStatus(TransactionStatus.saving);
    try {
      await _deleteTransaction(id);
      await load();
    } catch (e, st) {
      _setError('Erro ao excluir transação: $e');
      debugPrint('TransactionController.delete error: $e\n$st');
    }
  }

  // --- limpa o erro atual sem disparar reload ---
  void clearError() {
    if (_status == TransactionStatus.error) {
      _setStatus(TransactionStatus.idle);
      _errorMessage = null;
    }
  }

  // --- Helpers ---

  void _setStatus(TransactionStatus status) {
    _status = status;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = TransactionStatus.error;
    _errorMessage = message;
    notifyListeners();
  }
}
