import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/favorites_repository.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import '../widgets/article_card.dart';
import '../widgets/article_list.dart';
import '../widgets/state_views.dart';
import 'article_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.repository});

  final FavoritesRepository? repository;

  FavoritesRepository get _repo => repository ?? favoritesRepository;

  Future<void> _removeFavorite(BuildContext context, Article article) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await _repo.remove(article.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.removedFromFavorites)));
    } catch (error) {
      debugPrint('Erro ao remover favorito: $error');
      messenger.showSnackBar(SnackBar(content: Text(strings.favoritesError)));
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.clearAll),
        content: Text(strings.clearFavoritesConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _repo.clear();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.favoritesCleared)));
    } catch (error) {
      debugPrint('Erro ao limpar favoritos: $error');
      messenger.showSnackBar(SnackBar(content: Text(strings.favoritesError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final repo = _repo;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final favorites = repo.favorites;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.favorites),
            actions: [
              if (favorites.isNotEmpty)
                IconButton(
                  tooltip: strings.clearAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClearAll(context),
                ),
            ],
          ),
          body: favorites.isEmpty
              ? MessageView(
                  icon: Icons.favorite_border,
                  message: '${strings.noFavorites}\n\n${strings.noFavoritesHint}',
                )
              : _FavoritesList(
                  articles: favorites,
                  onRemove: (article) => _removeFavorite(context, article),
                ),
        );
      },
    );
  }
}

class _FavoritesList extends StatelessWidget {
  const _FavoritesList({
    required this.articles,
    required this.onRemove,
  });

  final List<Article> articles;
  final ValueChanged<Article> onRemove;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    Widget buildTile(int index) {
      final article = articles[index];
      return _FavoriteArticleTile(
        article: article,
        onTap: () => ArticleDetailScreen.open(context, article),
        onRemove: () => onRemove(article),
      );
    }

    if (width >= kWideLayoutBreakpoint) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: (124 * textScale).clamp(124, 280).toDouble(),
        ),
        itemCount: articles.length,
        itemBuilder: (context, index) => buildTile(index),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: articles.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) => buildTile(index),
    );
  }
}

class _FavoriteArticleTile extends StatelessWidget {
  const _FavoriteArticleTile({
    required this.article,
    required this.onTap,
    required this.onRemove,
  });

  final Article article;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: ArticleCard(
            article: article,
            onTap: onTap,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: strings.removeFavorite,
          icon: Icon(Icons.delete_outline, color: scheme.error),
          onPressed: onRemove,
        ),
      ],
    );
  }
}
