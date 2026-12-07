enum NewsErrorType {
  missingApiKey,
  noConnection,
  timeout,
  badRequest,
  unauthorized,
  rateLimited,
  server,
  invalidResponse,
}

/// Erro ao obter notícias. A mensagem apresentada ao utilizador é
/// obtida através de `AppStrings.newsError(type)`.
class NewsException implements Exception {
  const NewsException(this.type, [this.details]);

  final NewsErrorType type;
  final String? details;

  @override
  String toString() =>
      'NewsException($type${details == null ? '' : ': $details'})';
}
