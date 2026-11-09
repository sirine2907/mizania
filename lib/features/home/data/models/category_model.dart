import '../../domain/entities/category.dart';

class CategoryModel {
  final String id;
  final String name;
  final String emoji;
  final String tone;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tone,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      tone: json['tone'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'emoji': emoji, 'tone': tone};
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      emoji: emoji,
      tone: CategoryTone.values.byName(tone),
    );
  }
}
