import 'favorites_repository.dart';
import 'news_service.dart';

/// Instâncias partilhadas pelos ecrãs.
final NewsService newsService = NewsService();

// TODO(colega): substituir pela implementação persistente.
final FavoritesRepository favoritesRepository = InMemoryFavoritesRepository();
