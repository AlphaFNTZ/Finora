import '../../../../core/database/database_constants.dart';
import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.color,
    required super.type,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
    id: map[CategoryColumns.id] as String,
    name: map[CategoryColumns.name] as String,
    color: map[CategoryColumns.color] as String,
    type: map[CategoryColumns.type] as String,
  );

  Map<String, dynamic> toMap() => {
    CategoryColumns.id: id,
    CategoryColumns.name: name,
    CategoryColumns.color: color,
    CategoryColumns.type: type,
  };

  static CategoryModel get fallback => const CategoryModel(
    id: 'cat_outros',
    name: 'Outros',
    color: '#9AA3B2',
    type: 'both',
  );

  factory CategoryModel.fromEntity(CategoryEntity entity) => CategoryModel(
    id: entity.id,
    name: entity.name,
    color: entity.color,
    type: entity.type,
  );
}
