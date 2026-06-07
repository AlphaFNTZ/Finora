import 'package:flutter/material.dart';

import '../mapper/category_icons_mapper.dart';

class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.color,
    required this.type,
  });

  final String id;
  final String name;
  final String color;
  final String type;

  IconData get icon => CategoryIcons.fromName(name);
}
