import '../../../../core/database/database_constants.dart';
import '../../domain/entities/transactions_entity.dart';
import 'category_model.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.title,
    required super.amount,
    required super.type,
    required CategoryModel super.category,
    required super.date,
    super.notes,
    super.paymentMethod,
  });

  factory TransactionModel.fromMap(
    Map<String, dynamic> map, {
    Map<String, dynamic>? categoryMap,
  }) {
    final category = categoryMap != null
        ? CategoryModel.fromMap(categoryMap)
        : CategoryModel.fallback;

    return TransactionModel(
      id: map[TransactionColumns.id] as String,
      title: map[TransactionColumns.title] as String,
      amount: (map[TransactionColumns.amount] as num).toDouble(),
      type: map[TransactionColumns.type] as String,
      category: category,
      date: DateTime.parse(map[TransactionColumns.date] as String),
      notes: map[TransactionColumns.notes] as String?,
      paymentMethod: map[TransactionColumns.paymentMethod] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    TransactionColumns.id: id,
    TransactionColumns.title: title,
    TransactionColumns.amount: amount,
    TransactionColumns.type: type,
    TransactionColumns.categoryId: category.id,
    TransactionColumns.date: date.toIso8601String(),
    TransactionColumns.notes: notes,
    TransactionColumns.paymentMethod: paymentMethod,
    TransactionColumns.createdAt: DateTime.now().toIso8601String(),
  };

  factory TransactionModel.fromEntity(TransactionEntity entity) =>
      TransactionModel(
        id: entity.id,
        title: entity.title,
        amount: entity.amount,
        type: entity.type,
        category: CategoryModel.fromEntity(entity.category),
        date: entity.date,
        notes: entity.notes,
        paymentMethod: entity.paymentMethod,
      );
}
