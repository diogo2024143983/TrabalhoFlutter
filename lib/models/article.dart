/// Notícia apresentada na aplicação.
///
/// [Article.fromGNews] converte a resposta da API GNews.
/// [toJson]/[Article.fromJson] servem para guardar a notícia localmente
/// (ex.: favoritos), para que possa ser mostrada mesmo que já não exista na API.
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.url,
    required this.sourceName,
    this.imageUrl,
    this.sourceUrl,
    this.author,
    this.publishedAt,
    this.language,
  });

  final String id;
  final String title;
  final String description;
  final String content;
  final String url;
  final String sourceName;
  final String? imageUrl;
  final String? sourceUrl;
  final String? author;
  final DateTime? publishedAt;
  final String? language;

  /// A GNews corta o conteúdo e acrescenta "... [1234 chars]" no fim.
  static final RegExp _truncationMarker =
      RegExp(r'\s*(\.\.\.|…)?\s*\[\+?\d+\s*chars?\]\s*$');

  factory Article.fromGNews(Map<String, dynamic> json) {
    final source = json['source'] is Map<String, dynamic>
        ? json['source'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final url = _string(json['url']);
    final id = _string(json['id']);

    return Article(
      id: id.isNotEmpty ? id : url,
      title: _string(json['title']),
      description: _string(json['description']),
      content: _string(json['content']),
      url: url,
      imageUrl: _optional(json['image']),
      sourceName: _string(source['name']),
      sourceUrl: _optional(source['url']),
      author: _optional(json['author']),
      publishedAt: DateTime.tryParse(_string(json['publishedAt'])),
      language: _optional(json['lang']),
    );
  }

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: _string(json['id']),
        title: _string(json['title']),
        description: _string(json['description']),
        content: _string(json['content']),
        url: _string(json['url']),
        imageUrl: _optional(json['imageUrl']),
        sourceName: _string(json['sourceName']),
        sourceUrl: _optional(json['sourceUrl']),
        author: _optional(json['author']),
        publishedAt: DateTime.tryParse(_string(json['publishedAt'])),
        language: _optional(json['language']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'url': url,
        'imageUrl': imageUrl,
        'sourceName': sourceName,
        'sourceUrl': sourceUrl,
        'author': author,
        'publishedAt': publishedAt?.toIso8601String(),
        'language': language,
      };

  /// Conteúdo sem a marca de truncatura da API.
  String get readableContent =>
      content.replaceFirst(_truncationMarker, '').trim();

  /// `true` quando a API não devolveu o conteúdo integral.
  bool get isContentPartial =>
      content.trim().isEmpty || _truncationMarker.hasMatch(content);

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static String? _optional(Object? value) {
    final text = _string(value);
    return text.isEmpty ? null : text;
  }

  @override
  bool operator ==(Object other) => other is Article && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
