import 'categories_repository.dart';
import 'favorites_repository.dart';
import 'locale_service.dart';
import 'news_service.dart';

/// Instâncias partilhadas pelos ecrãs.
final NewsService newsService = NewsService();

final FavoritesRepository favoritesRepository = PrefsFavoritesRepository();

final CategoriesRepository categoriesRepository = PrefsCategoriesRepository();

final LocaleService localeService = LocaleService();
