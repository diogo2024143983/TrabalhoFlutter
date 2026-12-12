import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../models/news_category.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import '../widgets/article_list.dart';
import '../widgets/news_search_field.dart';
import '../widgets/state_views.dart';

/// Notícias de uma categoria, com atualização e pesquisa por palavras-chave.
class CategoryNewsScreen extends StatefulWidget {
  const CategoryNewsScreen({super.key, required this.category});

  final NewsCategory category;

  @override
  State<CategoryNewsScreen> createState() => _CategoryNewsScreenState();
}

class _CategoryNewsScreenState extends State<CategoryNewsScreen> {
  final _searchController = TextEditingController();

  Future<List<Article>>? _newsFuture;
  String? _language;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppStrings.of(context).languageCode;
    if (language != _language) {
      _language = language;
      _newsFuture = _loadNews();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Article>> _loadNews() => newsService.fetchTopHeadlines(
        category: widget.category.id,
        language: _language,
        query: _query,
      );

  void _search(String value) {
    FocusScope.of(context).unfocus();
    setState(() {
      _query = value.trim();
      _newsFuture = _loadNews();
    });
  }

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
    final categoryName = strings.categoryName(widget.category.id);

    return Scaffold(
      appBar: AppBar(title: Text(categoryName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: NewsSearchField(
              controller: _searchController,
              hintText: strings.searchInCategoryHint(categoryName),
              onSubmitted: _search,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Article>>(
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
                if (articles.isEmpty) {
                  return MessageView(
                    icon: Icons.search_off,
                    message: _query.isEmpty
                        ? strings.noNews
                        : strings.noResultsFor(_query),
                    actionLabel: strings.retry,
                    onAction: _refresh,
                  );
                }

                return ArticleListView(
                  articles: articles,
                  onRefresh: _refresh,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
