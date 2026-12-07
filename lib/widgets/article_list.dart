import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../screens/article_detail_screen.dart';
import 'article_card.dart';

/// Largura a partir da qual as notícias são mostradas em 2 colunas
/// (landscape / ecrãs largos).
const double kWideLayoutBreakpoint = 700;

/// Lista de notícias em formato sliver: 1 coluna em portrait,
/// grelha de 2 colunas quando há largura suficiente.
class ArticleSliverList extends StatelessWidget {
  const ArticleSliverList({super.key, required this.articles});

  final List<Article> articles;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    Widget card(int index) => ArticleCard(
          article: articles[index],
          onTap: () => ArticleDetailScreen.open(context, articles[index]),
        );

    if (width >= kWideLayoutBreakpoint) {
      // A altura acompanha o tamanho de letra escolhido pelo utilizador.
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      return SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: (124 * textScale).clamp(124, 280).toDouble(),
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => card(index),
          childCount: articles.length,
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: card(index),
        ),
        childCount: articles.length,
      ),
    );
  }
}

/// Lista completa com "puxar para atualizar".
class ArticleListView extends StatelessWidget {
  const ArticleListView({
    super.key,
    required this.articles,
    required this.onRefresh,
  });

  final List<Article> articles;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: ArticleSliverList(articles: articles),
            ),
          ],
        ),
      );
}
