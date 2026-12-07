import 'package:material_ui/material_ui.dart';

/// Categoria temática. O [id] corresponde ao parâmetro `category` da GNews.
/// O nome traduzido é obtido através de `AppStrings.categoryName(id)`.
class NewsCategory {
  const NewsCategory(this.id);

  final String id;

  IconData get icon => _icons[id] ?? Icons.article_outlined;

  /// Categorias suportadas pela GNews (lista local por omissão).
  static const List<NewsCategory> defaults = [
    NewsCategory('general'),
    NewsCategory('world'),
    NewsCategory('nation'),
    NewsCategory('business'),
    NewsCategory('technology'),
    NewsCategory('entertainment'),
    NewsCategory('sports'),
    NewsCategory('science'),
    NewsCategory('health'),
  ];

  static const Map<String, IconData> _icons = {
    'general': Icons.public,
    'world': Icons.language,
    'nation': Icons.flag_outlined,
    'business': Icons.trending_up,
    'technology': Icons.memory,
    'entertainment': Icons.movie_outlined,
    'sports': Icons.sports_soccer,
    'science': Icons.science_outlined,
    'health': Icons.health_and_safety_outlined,
  };

  Map<String, dynamic> toJson() => {'id': id};

  factory NewsCategory.fromJson(Map<String, dynamic> json) =>
      NewsCategory('${json['id'] ?? 'general'}');

  @override
  bool operator ==(Object other) => other is NewsCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
