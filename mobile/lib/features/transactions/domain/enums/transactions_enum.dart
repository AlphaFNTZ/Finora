enum TransactionType {
  income,    // receita
  expense,   // despesa
  transfer;  // transferência

  String get raw => name; // 'income' | 'expense' | 'transfer'

  static TransactionType fromRaw(String raw) =>
      TransactionType.values.firstWhere((e) => e.name == raw);

  bool get isIncome   => this == income;
  bool get isExpense  => this == expense;
  bool get isTransfer => this == transfer;
}