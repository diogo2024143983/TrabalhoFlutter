import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/article.dart';
import '../utils/api_config.dart';
import 'news_exception.dart';

/// Acesso à API REST da GNews (https://gnews.io/docs/v4).
class NewsService {
  NewsService({http.Client? client, String apiKey = ApiConfig.gnewsApiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey;

  final http.Client _client;
  final String _apiKey;

  static const _host = 'gnews.io';
  static const _timeout = Duration(seconds: 15);

  /// Máximo permitido pelo plano gratuito.
  static const maxResults = 10;

  /// Notícias principais de uma categoria, opcionalmente filtradas por [query].
  Future<List<Article>> fetchTopHeadlines({
    String category = 'general',
    String? language,
    String? query,
  }) {
    final q = query?.trim() ?? '';
    return _getArticles('top-headlines', {
      'category': category,
      if (language != null && language.isNotEmpty) 'lang': language,
      if (q.isNotEmpty) 'q': q,
    });
  }

  /// Pesquisa por palavras-chave. [language] nulo = todos os idiomas.
  Future<List<Article>> searchArticles({
    required String query,
    String? language,
  }) {
    final q = query.trim();
    if (q.isEmpty) return Future.value(const []);

    return _getArticles('search', {
      'q': q,
      'sortby': 'publishedAt',
      if (language != null && language.isNotEmpty) 'lang': language,
    });
  }

  Future<List<Article>> _getArticles(
    String endpoint,
    Map<String, String> params,
  ) async {
    if (_apiKey.isEmpty) {
      throw const NewsException(NewsErrorType.missingApiKey);
    }

    final uri = Uri.https(_host, '/api/v4/$endpoint', {
      ...params,
      'max': '$maxResults',
      'apikey': _apiKey,
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const NewsException(NewsErrorType.timeout);
    } on SocketException catch (e) {
      throw NewsException(NewsErrorType.noConnection, e.message);
    } on http.ClientException catch (e) {
      throw NewsException(NewsErrorType.noConnection, e.message);
    }

    _checkStatus(response);

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic> || decoded['articles'] is! List) {
        throw const NewsException(NewsErrorType.invalidResponse);
      }

      // A API pode devolver a mesma notícia mais do que uma vez
      // (por exemplo, republicada por outra fonte): mantém só a primeira.
      final seen = <String>{};
      return (decoded['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Article.fromGNews)
          .where((a) => a.title.isNotEmpty && a.url.isNotEmpty)
          .where((a) => seen.add(a.url) & seen.add(_titleKey(a.title)))
          .toList(growable: false);
    } on FormatException catch (e) {
      throw NewsException(NewsErrorType.invalidResponse, e.message);
    } on TypeError catch (e) {
      throw NewsException(NewsErrorType.invalidResponse, '$e');
    }
  }

  static String _titleKey(String title) =>
      'title:${title.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim()}';

  void _checkStatus(http.Response response) {
    final code = response.statusCode;
    if (code == 200) return;

    final type = switch (code) {
      400 => NewsErrorType.badRequest,
      401 || 403 => NewsErrorType.unauthorized,
      429 => NewsErrorType.rateLimited,
      >= 500 => NewsErrorType.server,
      _ => NewsErrorType.invalidResponse,
    };
    throw NewsException(type, 'HTTP $code');
  }
}
