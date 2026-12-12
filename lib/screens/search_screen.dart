import 'package:material_ui/material_ui.dart';

import '../models/article.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import '../widgets/article_list.dart';
import '../widgets/news_search_field.dart';
import '../widgets/state_views.dart';

/// Pesquisa por palavras-chave com filtro de idioma.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// '' = todos os idiomas.
  static const _languages = ['', 'pt', 'en', 'es', 'fr', 'de', 'it'];

  final _searchController = TextEditingController();

  Future<List<Article>>? _resultsFuture;
  String _query = '';
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Por omissão filtra pelo idioma da app.
    _language ??= AppStrings.of(context).languageCode;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Article>> _loadResults() => newsService.searchArticles(
        query: _query,
        language: _language,
      );

  void _search(String value) {
    FocusScope.of(context).unfocus();
    final query = value.trim();
    setState(() {
      _query = query;
      _resultsFuture = query.isEmpty ? null : _loadResults();
    });
  }

  void _changeLanguage(String? language) {
    if (language == null) return;
    setState(() {
      _language = language;
      if (_query.isNotEmpty) _resultsFuture = _loadResults();
    });
  }

  Future<void> _refresh() async {
    if (_query.isEmpty) return;
    final future = _loadResults();
    setState(() {
      _resultsFuture = future;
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
      appBar: AppBar(title: Text(strings.search)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: NewsSearchField(
                    controller: _searchController,
                    hintText: strings.searchHint,
                    onSubmitted: _search,
                    autofocus: true,
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: strings.languageFilter,
                  child: DropdownButton<String>(
                    value: _language,
                    icon: const Icon(Icons.translate),
                    underline: const SizedBox.shrink(),
                    onChanged: _changeLanguage,
                    items: [
                      for (final code in _languages)
                        DropdownMenuItem(
                          value: code,
                          child: Text(
                            code.isEmpty
                                ? strings.allLanguages
                                : strings.languageName(code),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildResults(strings)),
        ],
      ),
    );
  }

  Widget _buildResults(AppStrings strings) {
    if (_resultsFuture == null) {
      return MessageView(icon: Icons.manage_search, message: strings.searchPrompt);
    }

    return FutureBuilder<List<Article>>(
      future: _resultsFuture,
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
            message: strings.noResultsFor(_query),
          );
        }

        return ArticleListView(articles: articles, onRefresh: _refresh);
      },
    );
  }
}
