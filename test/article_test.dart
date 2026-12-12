import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/services/news_exception.dart';
import 'package:u_fetch/services/news_service.dart';

void main() {
  const gnewsJson = {
    'id': 'abc123',
    'title': 'Título',
    'description': 'Resumo',
    'content': 'Conteúdo parcial... [1234 chars]',
    'url': 'https://example.com/noticia',
    'image': 'https://example.com/img.jpg',
    'publishedAt': '2026-12-07T10:30:00Z',
    'lang': 'pt',
    'source': {'name': 'Fonte X', 'url': 'https://example.com'},
  };

  test('Article.fromGNews converte a resposta da API', () {
    final article = Article.fromGNews(gnewsJson);

    expect(article.id, 'abc123');
    expect(article.sourceName, 'Fonte X');
    expect(article.publishedAt, DateTime.utc(2026, 12, 7, 10, 30));
    expect(article.isContentPartial, isTrue);
    expect(article.readableContent, 'Conteúdo parcial');
  });

  test('toJson/fromJson preservam a notícia', () {
    final original = Article.fromGNews(gnewsJson);
    final copy = Article.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );

    expect(copy.title, original.title);
    expect(copy.url, original.url);
    expect(copy.publishedAt, original.publishedAt);
  });

  test('NewsService devolve lista de artigos', () async {
    late Uri requested;
    final client = MockClient((request) async {
      requested = request.url;
      return http.Response.bytes(
        utf8.encode(jsonEncode({'totalArticles': 1, 'articles': [gnewsJson]})),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = NewsService(client: client, apiKey: 'test');

    final articles = await service.fetchTopHeadlines(
      category: 'sports',
      language: 'pt',
    );
    expect(articles, hasLength(1));
    expect(articles.first.title, 'Título');
    expect(requested.path, '/api/v4/top-headlines');
    expect(requested.queryParameters['category'], 'sports');
    expect(requested.queryParameters['lang'], 'pt');
  });

  test('NewsService remove notícias repetidas', () async {
    final duplicate = {...gnewsJson, 'id': 'outro-id'};
    final client = MockClient((request) async => http.Response.bytes(
          utf8.encode(jsonEncode({
            'articles': [gnewsJson, duplicate],
          })),
          200,
        ));
    final service = NewsService(client: client, apiKey: 'test');

    final articles = await service.fetchTopHeadlines();
    expect(articles, hasLength(1));
  });

  test('NewsService converte erros HTTP em NewsException', () async {
    final client = MockClient((request) async => http.Response('', 429));
    final service = NewsService(client: client, apiKey: 'test');

    expect(
      service.fetchTopHeadlines(),
      throwsA(isA<NewsException>()
          .having((e) => e.type, 'type', NewsErrorType.rateLimited)),
    );
  });

  test('NewsService sem chave lança missingApiKey', () async {
    final service = NewsService(apiKey: '');

    expect(
      service.fetchTopHeadlines(),
      throwsA(isA<NewsException>()
          .having((e) => e.type, 'type', NewsErrorType.missingApiKey)),
    );
  });
}
