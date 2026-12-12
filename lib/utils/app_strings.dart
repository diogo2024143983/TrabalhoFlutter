import 'package:material_ui/material_ui.dart';

import '../services/news_exception.dart';

/// Textos da interface em Português e Inglês (mesmo padrão das aulas).
/// Uso: `final strings = AppStrings.of(context);`
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context));

  bool get _isPt => locale.languageCode.toLowerCase() == 'pt';

  /// Código de idioma usado nos pedidos à API.
  String get languageCode => _isPt ? 'pt' : 'en';

  // Geral
  String get appName => 'U-Fetch';
  String get appTagline =>
      _isPt ? 'As notícias que te interessam' : 'The news you care about';
  String get loading => _isPt ? 'A carregar…' : 'Loading…';
  String get retry => _isPt ? 'Tentar novamente' : 'Try again';
  String get clear => _isPt ? 'Limpar' : 'Clear';
  String get inDevelopment =>
      _isPt ? 'Secção em desenvolvimento.' : 'Section under development.';

  // Navegação
  String get home => _isPt ? 'Início' : 'Home';
  String get categories => _isPt ? 'Categorias' : 'Categories';
  String get favorites => _isPt ? 'Favoritos' : 'Favorites';
  String get settings => _isPt ? 'Configurações' : 'Settings';

  // Home
  String get featured => _isPt ? 'Em destaque' : 'Featured';
  String get recent => _isPt ? 'Recentes' : 'Latest';
  String get noNews =>
      _isPt ? 'Não existem notícias disponíveis.' : 'No news available.';

  // Pesquisa
  String get search => _isPt ? 'Pesquisar' : 'Search';
  String get searchHint =>
      _isPt ? 'Pesquisar notícias…' : 'Search news…';
  String searchInCategoryHint(String category) =>
      _isPt ? 'Pesquisar em $category…' : 'Search in $category…';
  String get searchPrompt => _isPt
      ? 'Escreve uma ou mais palavras-chave para pesquisar notícias.'
      : 'Type one or more keywords to search for news.';
  String noResultsFor(String query) => _isPt
      ? 'Não foram encontradas notícias para "$query".'
      : 'No news found for "$query".';
  String get languageFilter => _isPt ? 'Idioma' : 'Language';
  String get allLanguages => _isPt ? 'Todos' : 'All';

  String languageName(String code) =>
      (_isPt ? _ptLanguages : _enLanguages)[code] ?? code.toUpperCase();

  static const Map<String, String> _ptLanguages = {
    'pt': 'Português',
    'en': 'Inglês',
    'es': 'Espanhol',
    'fr': 'Francês',
    'de': 'Alemão',
    'it': 'Italiano',
  };

  static const Map<String, String> _enLanguages = {
    'pt': 'Portuguese',
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
    'de': 'German',
    'it': 'Italian',
  };

  // Detalhe
  String get source => _isPt ? 'Fonte' : 'Source';
  String get author => _isPt ? 'Autor' : 'Author';
  String get published => _isPt ? 'Publicado' : 'Published';
  String get openOriginal =>
      _isPt ? 'Abrir notícia original' : 'Open original article';
  String get couldNotOpenLink =>
      _isPt ? 'Não foi possível abrir a ligação.' : 'Could not open the link.';
  String get partialContent => _isPt
      ? 'A API não disponibiliza o conteúdo integral desta notícia. '
          'Abre a notícia original para a leres na íntegra.'
      : 'The full content of this article is not available through the API. '
          'Open the original article to read it in full.';
  String get addFavorite =>
      _isPt ? 'Adicionar aos favoritos' : 'Add to favorites';
  String get removeFavorite =>
      _isPt ? 'Remover dos favoritos' : 'Remove from favorites';
  String get addedToFavorites =>
      _isPt ? 'Adicionada aos favoritos.' : 'Added to favorites.';
  String get removedFromFavorites =>
      _isPt ? 'Removida dos favoritos.' : 'Removed from favorites.';
  String get favoritesError => _isPt
      ? 'Não foi possível atualizar os favoritos.'
      : 'Could not update favorites.';
  String get noFavorites => _isPt
      ? 'Ainda não tens notícias guardadas nos favoritos.'
      : 'You have no saved favorite articles yet.';
  String get noFavoritesHint => _isPt
      ? 'Abre uma notícia e toca no ícone de coração para a guardares aqui.'
      : 'Open an article and tap the heart icon to save it here.';
  String get clearAll => _isPt ? 'Limpar tudo' : 'Clear all';
  String get clearFavoritesConfirm => _isPt
      ? 'Remover todas as notícias dos favoritos?'
      : 'Remove all articles from favorites?';
  String get cancel => _isPt ? 'Cancelar' : 'Cancel';
  String get confirm => _isPt ? 'Confirmar' : 'Confirm';
  String get favoritesCleared =>
      _isPt ? 'Favoritos limpos.' : 'Favorites cleared.';

  // Configurações
  String get appLanguage =>
      _isPt ? 'Idioma da aplicação' : 'App language';
  String get appLanguageSubtitle => _isPt
      ? 'Define o idioma da interface e das notícias'
      : 'Sets the interface and news language';
  String get systemLanguage =>
      _isPt ? 'Idioma do dispositivo' : 'Device language';
  String get systemLanguageHint => _isPt
      ? 'Segue as definições do telemóvel'
      : 'Follows your device settings';
  String get portuguese => _isPt ? 'Português' : 'Portuguese';
  String get english => _isPt ? 'Inglês' : 'English';
  String get dataAndStorage => _isPt ? 'Dados guardados' : 'Saved data';
  String savedFavoritesCount(int count) => _isPt
      ? (count == 1 ? '1 notícia guardada' : '$count notícias guardadas')
      : (count == 1 ? '1 saved article' : '$count saved articles');
  String savedCategoriesCount(int count) => _isPt
      ? '$count categorias guardadas'
      : '$count saved categories';
  String get resetCategories =>
      _isPt ? 'Repor categorias padrão' : 'Reset default categories';
  String get categoriesReset =>
      _isPt ? 'Categorias repostas.' : 'Categories reset to defaults.';
  String get about => _isPt ? 'Sobre' : 'About';
  String get newsSource => _isPt ? 'Fonte de notícias' : 'News source';
  String get version => _isPt ? 'Versão' : 'Version';

  // Categorias
  String categoryName(String id) =>
      (_isPt ? _ptCategories : _enCategories)[id] ?? id;

  static const Map<String, String> _ptCategories = {
    'general': 'Geral',
    'world': 'Mundo',
    'nation': 'Nacional',
    'business': 'Economia',
    'technology': 'Tecnologia',
    'entertainment': 'Cultura e Entretenimento',
    'sports': 'Desporto',
    'science': 'Ciência',
    'health': 'Saúde',
  };

  static const Map<String, String> _enCategories = {
    'general': 'General',
    'world': 'World',
    'nation': 'Nation',
    'business': 'Business',
    'technology': 'Technology',
    'entertainment': 'Entertainment',
    'sports': 'Sports',
    'science': 'Science',
    'health': 'Health',
  };

  // Erros
  String get unexpectedError =>
      _isPt ? 'Ocorreu um erro inesperado.' : 'An unexpected error occurred.';

  String errorMessage(Object error) =>
      error is NewsException ? newsError(error.type) : unexpectedError;

  String newsError(NewsErrorType type) => switch (type) {
        NewsErrorType.missingApiKey => _isPt
            ? 'Chave da API não configurada. Consulta o README.'
            : 'API key not configured. See the README.',
        NewsErrorType.noConnection => _isPt
            ? 'Sem ligação à Internet. Verifica a tua ligação.'
            : 'No Internet connection. Please check your connection.',
        NewsErrorType.timeout => _isPt
            ? 'O serviço demorou demasiado a responder.'
            : 'The service took too long to respond.',
        NewsErrorType.badRequest => _isPt
            ? 'Pesquisa inválida. Experimenta outras palavras-chave.'
            : 'Invalid search. Try other keywords.',
        NewsErrorType.unauthorized => _isPt
            ? 'Chave da API inválida ou sem permissões.'
            : 'Invalid API key or insufficient permissions.',
        NewsErrorType.rateLimited => _isPt
            ? 'Limite de pedidos à API atingido. Tenta mais tarde.'
            : 'API request limit reached. Try again later.',
        NewsErrorType.server => _isPt
            ? 'O serviço de notícias está indisponível.'
            : 'The news service is unavailable.',
        NewsErrorType.invalidResponse => _isPt
            ? 'Resposta inválida do serviço de notícias.'
            : 'Invalid response from the news service.',
      };
}
