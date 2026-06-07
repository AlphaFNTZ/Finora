import 'category_entity.dart';

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.notes,
    this.paymentMethod,
  });

  final String id;
  final String title;
  final double amount;
  final String type; // 'income' | 'expense' | 'transfer'
  final CategoryEntity category;
  final DateTime date;
  final String? notes;
  final String? paymentMethod;
}
