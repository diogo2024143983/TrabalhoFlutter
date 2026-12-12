import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import '../widgets/article_list.dart';
import '../widgets/featured_article_card.dart';
import '../widgets/state_views.dart';
import 'article_detail_screen.dart';
import 'main_shell.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  /// Permite abrir outro separador (Categorias/Favoritos) a partir da Home.
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _featuredCount = 4;

  Future<List<Article>>? _newsFuture;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Recarrega quando o idioma da app muda.
    final language = AppStrings.of(context).languageCode;
    if (language != _language) {
      _language = language;
      _newsFuture = _loadNews();
    }
  }

  Future<List<Article>> _loadNews() =>
      newsService.fetchTopHeadlines(language: _language);

  Future<void> _refresh() async {
    final future = _loadNews();
    setState(() {
      _newsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // O erro é apresentado pelo FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appName),
        actions: [
          IconButton(
            tooltip: strings.search,
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Article>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _refresh);
          }

          final articles = snapshot.data ?? const <Article>[];
          final featured = articles.take(_featuredCount).toList();
          final recent = articles.skip(_featuredCount).toList()
            ..sort((a, b) => (b.publishedAt ?? DateTime(0))
                .compareTo(a.publishedAt ?? DateTime(0)));

          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _HomeHeader(onOpenTab: widget.onOpenTab),
                ),
                if (articles.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: Icons.inbox_outlined,
                      message: strings.noNews,
                      actionLabel: strings.retry,
                      onAction: _refresh,
                    ),
                  )
                else ...[
                  _SectionTitle(strings.featured),
                  SliverToBoxAdapter(child: _FeaturedCarousel(featured)),
                  if (recent.isNotEmpty) ...[
                    _SectionTitle(strings.recent),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      sliver: ArticleSliverList(articles: recent),
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Nome da app, elemento gráfico e acessos rápidos.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final titleRow = Row(
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 26,
            backgroundColor: scheme.primary,
            child:
                Icon(Icons.newspaper_rounded, size: 30, color: scheme.onPrimary),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  strings.appName,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              Text(
                strings.appTagline,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ],
    );

    final shortcuts = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionChip(
          avatar: const Icon(Icons.category_outlined),
          label: Text(strings.categories),
          onPressed: () => onOpenTab(AppTab.categories),
        ),
        ActionChip(
          avatar: const Icon(Icons.favorite_border),
          label: Text(strings.favorites),
          onPressed: () => onOpenTab(AppTab.favorites),
        ),
      ],
    );

    // Em landscape/ecrãs largos, os atalhos ficam na mesma linha do título
    // para deixar mais espaço vertical às notícias.
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: EdgeInsets.all(isWide ? 12 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
        ),
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(child: titleRow),
                const SizedBox(width: 12),
                shortcuts,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titleRow, const SizedBox(height: 12), shortcuts],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
}

/// Carrossel horizontal com as notícias em destaque.
class _FeaturedCarousel extends StatelessWidget {
  const _FeaturedCarousel(this.articles);

  final List<Article> articles;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final cardWidth = isLandscape ? size.width * 0.42 : size.width * 0.82;
    final height = isLandscape ? 200.0 : 230.0;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: articles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: cardWidth,
          child: FeaturedArticleCard(
            article: articles[index],
            onTap: () => ArticleDetailScreen.open(context, articles[index]),
          ),
        ),
      ),
    );
  }
}
