import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/article.dart';

/// Contrato dos favoritos. Os ecrãs usam apenas esta interface.
///
/// É um [ChangeNotifier]: os widgets que usam `ListenableBuilder` são
/// atualizados automaticamente quando um favorito é adicionado ou removido.
abstract class FavoritesRepository extends ChangeNotifier {
  /// Favoritos já carregados, do mais recente para o mais antigo.
  List<Article> get favorites;

  /// Carrega os favoritos guardados (chamado no arranque da app).
  Future<void> load();

  bool isFavorite(String articleId);

  Future<void> add(Article article);

  Future<void> remove(String articleId);

  Future<void> clear();

  Future<void> toggle(Article article) =>
      isFavorite(article.id) ? remove(article.id) : add(article);
}

/// Implementação persistente com [SharedPreferences] e JSON (`Article.toJson`/`fromJson`).
class PrefsFavoritesRepository extends FavoritesRepository {
  PrefsFavoritesRepository({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  static const _storageKey = 'ufetch_favorites_v1';

  final Future<SharedPreferences> Function() _prefsProvider;
  final List<Article> _items = [];

  @override
  List<Article> get favorites => List.unmodifiable(_items);

  @override
  Future<void> load() async {
    final prefs = await _prefsProvider();
    final raw = prefs.getString(_storageKey);
    _items.clear();

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map<String, dynamic>) {
              final article = Article.fromJson(entry);
              if (article.id.isNotEmpty && article.title.isNotEmpty) {
                _items.add(article);
              }
            }
          }
        }
      } catch (error, stackTrace) {
        debugPrint('Erro ao descodificar favoritos: $error\n$stackTrace');
      }
    }

    notifyListeners();
  }

  @override
  bool isFavorite(String articleId) => _items.any((a) => a.id == articleId);

  @override
  Future<void> add(Article article) async {
    if (isFavorite(article.id)) return;
    _items.insert(0, article);
    try {
      await _save();
    } catch (_) {
      _items.removeWhere((a) => a.id == article.id);
      rethrow;
    }
    notifyListeners();
  }

  @override
  Future<void> remove(String articleId) async {
    final index = _items.indexWhere((a) => a.id == articleId);
    if (index == -1) return;
    final removed = _items.removeAt(index);
    try {
      await _save();
    } catch (_) {
      _items.insert(index, removed);
      rethrow;
    }
    notifyListeners();
  }

  @override
  Future<void> clear() async {
    if (_items.isEmpty) return;
    final backup = List<Article>.from(_items);
    _items.clear();
    try {
      await _save();
    } catch (_) {
      _items.addAll(backup);
      rethrow;
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await _prefsProvider();
    final encoded = jsonEncode(_items.map((a) => a.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}

/// Implementação em memória (útil para testes sem persistência).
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

  @override
  Future<void> clear() async {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
