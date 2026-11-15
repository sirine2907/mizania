import 'package:equatable/equatable.dart';

/// Which tint a category uses. The domain layer doesn't know about Flutter
/// colors, the presentation layer maps each tone to a color.
enum CategoryTone { coral, sky, mint, yellow, violet }

enum CategoryKind { expense, income }

class Category extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final CategoryTone tone;
  final CategoryKind kind;

  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tone,
    this.kind = CategoryKind.expense,
  });

  @override
  List<Object?> get props => [id, name, emoji, tone, kind];
}
