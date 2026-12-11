import 'package:material_ui/material_ui.dart';

import '../models/news_category.dart';
import '../services/categories_repository.dart';
import '../services/service_locator.dart';
import '../utils/app_strings.dart';
import 'category_news_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, this.repository});

  final CategoriesRepository? repository;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final repo = repository ?? categoriesRepository;

    return Scaffold(
      appBar: AppBar(title: Text(strings.categories)),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final categories = repo.categories;

          return LayoutBuilder(
            builder: (context, constraints) {
              // Mais colunas quando há mais espaço (landscape).
              final columns = (constraints.maxWidth / 180).floor().clamp(2, 5);

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) =>
                    _CategoryTile(category: categories[index]),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final NewsCategory category;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = strings.categoryName(category.id);

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.secondaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CategoryNewsScreen(category: category),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Icon(
                  category.icon,
                  size: 36,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
