import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/news_category.dart';

/// Contrato para persistir e recuperar a lista de categorias temáticas.
abstract class CategoriesRepository extends ChangeNotifier {
  List<NewsCategory> get categories;

  Future<void> load();

  Future<void> save(List<NewsCategory> categories);

  Future<void> resetToDefaults();
}

/// Implementação persistente com [SharedPreferences] e JSON.
class PrefsCategoriesRepository extends CategoriesRepository {
  PrefsCategoriesRepository({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  static const _storageKey = 'ufetch_categories_v1';

  final Future<SharedPreferences> Function() _prefsProvider;
  List<NewsCategory> _categories = List.of(NewsCategory.defaults);

  @override
  List<NewsCategory> get categories => List.unmodifiable(_categories);

  @override
  Future<void> load() async {
    final prefs = await _prefsProvider();
    final raw = prefs.getString(_storageKey);

    if (raw == null || raw.isEmpty) {
      _categories = List.of(NewsCategory.defaults);
      await _persist(prefs, _categories);
      notifyListeners();
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = <NewsCategory>[];
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            final category = NewsCategory.fromJson(entry);
            if (category.id.isNotEmpty && !loaded.contains(category)) {
              loaded.add(category);
            }
          }
        }
        if (loaded.isNotEmpty) {
          _categories = loaded;
          notifyListeners();
          return;
        }
      }
    } catch (error, stackTrace) {
      debugPrint('Erro ao descodificar categorias: $error\n$stackTrace');
    }

    _categories = List.of(NewsCategory.defaults);
    notifyListeners();
  }

  @override
  Future<void> save(List<NewsCategory> categories) async {
    final next = categories.isEmpty
        ? List.of(NewsCategory.defaults)
        : List.of(categories);
    final prefs = await _prefsProvider();
    await _persist(prefs, next);
    _categories = next;
    notifyListeners();
  }

  @override
  Future<void> resetToDefaults() => save(NewsCategory.defaults);

  Future<void> _persist(
    SharedPreferences prefs,
    List<NewsCategory> list,
  ) async {
    final encoded = jsonEncode(list.map((c) => c.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
