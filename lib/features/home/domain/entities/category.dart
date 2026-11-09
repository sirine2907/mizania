import 'package:equatable/equatable.dart';

/// Which tint a category uses. The domain layer doesn't know about Flutter
/// colors, the presentation layer maps each tone to a color.
enum CategoryTone { coral, sky, mint, yellow, violet }

class Category extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final CategoryTone tone;

  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tone,
  });

  @override
  List<Object?> get props => [id, name, emoji, tone];
}
