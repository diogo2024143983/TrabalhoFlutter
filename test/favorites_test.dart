import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_fetch/models/article.dart';
import 'package:u_fetch/screens/favorites_screen.dart';
import 'package:u_fetch/services/favorites_repository.dart';

void main() {
  final sampleArticle = Article(
    id: 'art-1',
    title: 'Notícia de Teste',
    description: 'Resumo da notícia',
    content: 'Conteúdo completo da notícia',
    url: 'https://example.com/art-1',
    sourceName: 'Fonte Teste',
    publishedAt: DateTime.utc(2026, 12, 10, 12, 0),
    language: 'pt',
  );

  final secondArticle = Article(
    id: 'art-2',
    title: 'Segunda Notícia',
    description: 'Outro resumo',
    content: 'Outro conteúdo',
    url: 'https://example.com/art-2',
    sourceName: 'Outra Fonte',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PrefsFavoritesRepository persiste e recupera favoritos entre instâncias',
      () async {
    final repo1 = PrefsFavoritesRepository();
    await repo1.load();
    expect(repo1.favorites, isEmpty);

    await repo1.add(sampleArticle);
    await repo1.add(sampleArticle); // duplicado ignorado
    await repo1.add(secondArticle);

    expect(repo1.favorites, hasLength(2));
    expect(repo1.favorites.first.id, 'art-2'); // mais recente primeiro

    // Simula reiniciar a app com nova instância
    final repo2 = PrefsFavoritesRepository();
    await repo2.load();

    expect(repo2.favorites, hasLength(2));
    expect(repo2.isFavorite('art-1'), isTrue);
    expect(repo2.favorites.last.title, 'Notícia de Teste');
    expect(repo2.favorites.last.sourceName, 'Fonte Teste');
    expect(repo2.favorites.last.publishedAt, sampleArticle.publishedAt);
  });

  test('PrefsFavoritesRepository remove e limpa favoritos persistidos',
      () async {
    final repo = PrefsFavoritesRepository();
    await repo.load();
    await repo.add(sampleArticle);
    await repo.add(secondArticle);

    await repo.remove('art-1');
    expect(repo.isFavorite('art-1'), isFalse);
    expect(repo.favorites, hasLength(1));

    await repo.clear();
    expect(repo.favorites, isEmpty);

    final repoReloaded = PrefsFavoritesRepository();
    await repoReloaded.load();
    expect(repoReloaded.favorites, isEmpty);
  });

  test('PrefsFavoritesRepository tolera JSON corrompido sem falhar', () async {
    SharedPreferences.setMockInitialValues({
      'ufetch_favorites_v1': 'isto-nao-e-json',
    });

    final repo = PrefsFavoritesRepository();
    await repo.load();
    expect(repo.favorites, isEmpty);
  });

  testWidgets('FavoritesScreen mostra estado vazio e permite remover favoritos',
      (tester) async {
    final repo = InMemoryFavoritesRepository();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('pt'), Locale('en')],
        home: FavoritesScreen(repository: repo),
      ),
    );

    expect(
      find.textContaining('Ainda não tens notícias guardadas nos favoritos.'),
      findsOneWidget,
    );

    await repo.add(sampleArticle);
    await tester.pump();

    expect(find.text('Notícia de Teste'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Notícia de Teste'), findsNothing);
    expect(
      find.textContaining('Ainda não tens notícias guardadas nos favoritos.'),
      findsOneWidget,
    );
  });
}
