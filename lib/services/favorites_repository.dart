import 'package:flutter/foundation.dart';

import '../models/article.dart';

/// Contrato dos favoritos. Os ecrãs usam apenas esta interface.
///
/// É um [ChangeNotifier]: os widgets que usam `ListenableBuilder` são
/// atualizados automaticamente quando um favorito é adicionado ou removido.
///
/// TODO(colega): criar uma implementação persistente
/// (SharedPreferences/Firestore) e trocá-la em `services/service_locator.dart`.
abstract class FavoritesRepository extends ChangeNotifier {
  /// Favoritos já carregados, do mais recente para o mais antigo.
  List<Article> get favorites;

  /// Carrega os favoritos guardados (chamado no arranque da app).
  Future<void> load();

  bool isFavorite(String articleId);

  Future<void> add(Article article);

  Future<void> remove(String articleId);

  Future<void> toggle(Article article) =>
      isFavorite(article.id) ? remove(article.id) : add(article);
}

/// Implementação temporária em memória (perde-se ao fechar a app).
class InMemoryFavoritesRepository extends FavoritesRepository {
  final List<Article> _items = [];

  @override
  List<Article> get favorites => List.unmodifiable(_items);

  @override
  Future<void> load() async {}

  @override
  bool isFavorite(String articleId) => _items.any((a) => a.id == articleId);

  @override
  Future<void> add(Article article) async {
    if (isFavorite(article.id)) return;
    _items.insert(0, article);
    notifyListeners();
  }

  @override
  Future<void> remove(String articleId) async {
    _items.removeWhere((a) => a.id == articleId);
    notifyListeners();
  }
}
