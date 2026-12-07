import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import '../utils/date_format.dart';
import '../widgets/article_image.dart';

class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key, required this.article});

  final Article article;

  /// Navegação explícita com passagem do objeto pelo construtor.
  static Future<void> open(BuildContext context, Article article) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ArticleDetailScreen(article: article),
        ),
      );

  Future<void> _openOriginal(BuildContext context) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(article.url);

    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (error) {
        debugPrint('Erro ao abrir ${article.url}: $error');
      }
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(strings.couldNotOpenLink)));
    }
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final wasFavorite = favoritesRepository.isFavorite(article.id);

    try {
      await favoritesRepository.toggle(article);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(wasFavorite
              ? strings.removedFromFavorites
              : strings.addedToFavorites),
        ));
    } catch (error) {
      debugPrint('Erro nos favoritos: $error');
      messenger.showSnackBar(SnackBar(content: Text(strings.favoritesError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          article.sourceName.isEmpty ? strings.appName : article.sourceName,
        ),
        actions: [
          ListenableBuilder(
            listenable: favoritesRepository,
            builder: (context, _) {
              final isFavorite = favoritesRepository.isFavorite(article.id);
              return IconButton(
                tooltip:
                    isFavorite ? strings.removeFavorite : strings.addFavorite,
                isSelected: isFavorite,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
                onPressed: () => _toggleFavorite(context),
              );
            },
          ),
        ],
      ),
      body: OrientationBuilder(
        builder: (context, orientation) {
          final image = AspectRatio(
            aspectRatio: 16 / 9,
            child: ArticleImage(url: article.imageUrl),
          );

          if (orientation == Orientation.landscape) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: image,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(0, 16, 16, 24),
                    child: _buildBody(context, strings),
                  ),
                ),
              ],
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                image,
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildBody(context, strings),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppStrings strings) {
    final theme = Theme.of(context);
    final content = article.readableContent;
    final showContent = content.isNotEmpty && content != article.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(article.title, style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            if (article.sourceName.isNotEmpty)
              _MetaItem(
                icon: Icons.source_outlined,
                text: '${strings.source}: ${article.sourceName}',
              ),
            if (article.author != null)
              _MetaItem(
                icon: Icons.person_outline,
                text: '${strings.author}: ${article.author}',
              ),
            if (article.publishedAt != null)
              _MetaItem(
                icon: Icons.schedule,
                text:
                    '${strings.published}: ${formatDateTime(article.publishedAt)}',
              ),
          ],
        ),
        const Divider(height: 32),
        if (article.description.isNotEmpty)
          Text(
            article.description,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
        if (showContent) ...[
          const SizedBox(height: 16),
          Text(content, style: theme.textTheme.bodyLarge),
        ],
        if (article.isContentPartial) ...[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.partialContent,
                      style: TextStyle(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _openOriginal(context),
          icon: const Icon(Icons.open_in_new),
          label: Text(strings.openOriginal),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
