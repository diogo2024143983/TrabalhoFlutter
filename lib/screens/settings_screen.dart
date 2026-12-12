import 'package:material_ui/material_ui.dart';

import '../services/categories_repository.dart';
import '../services/favorites_repository.dart';
import '../services/locale_service.dart';
import '../services/service_locator.dart' as locator;
import '../utils/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onLocaleChanged,
    this.localeService,
    this.favoritesRepository,
    this.categoriesRepository,
  });

  final ValueChanged<Locale?> onLocaleChanged;
  final LocaleService? localeService;
  final FavoritesRepository? favoritesRepository;
  final CategoriesRepository? categoriesRepository;

  LocaleService get _localeSvc => localeService ?? locator.localeService;
  FavoritesRepository get _favRepo =>
      favoritesRepository ?? locator.favoritesRepository;
  CategoriesRepository get _catRepo =>
      categoriesRepository ?? locator.categoriesRepository;

  Future<void> _confirmClearFavorites(BuildContext context) async {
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
      await _favRepo.clear();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.favoritesCleared)));
    } catch (error) {
      debugPrint('Erro ao limpar favoritos: $error');
      messenger.showSnackBar(SnackBar(content: Text(strings.favoritesError)));
    }
  }

  Future<void> _resetCategories(BuildContext context) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _catRepo.resetToDefaults();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.categoriesReset)));
    } catch (error) {
      debugPrint('Erro ao repor categorias: $error');
      messenger.showSnackBar(SnackBar(content: Text(strings.unexpectedError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final merged = Listenable.merge([_localeSvc, _favRepo, _catRepo]);

    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListenableBuilder(
        listenable: merged,
        builder: (context, _) {
          final currentCode = _localeSvc.locale?.languageCode;
          final favCount = _favRepo.favorites.length;
          final catCount = _catRepo.categories.length;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _SectionHeader(strings.appLanguage),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.translate),
                          title: Text(strings.appLanguage),
                          subtitle: Text(strings.appLanguageSubtitle),
                        ),
                        const Divider(height: 1),
                        _LanguageOptionTile(
                          title: strings.systemLanguage,
                          subtitle: strings.systemLanguageHint,
                          selected: currentCode == null,
                          onTap: () => onLocaleChanged(null),
                        ),
                        const Divider(height: 1),
                        _LanguageOptionTile(
                          title: strings.portuguese,
                          selected: currentCode == 'pt',
                          onTap: () => onLocaleChanged(const Locale('pt')),
                        ),
                        const Divider(height: 1),
                        _LanguageOptionTile(
                          title: strings.english,
                          selected: currentCode == 'en',
                          onTap: () => onLocaleChanged(const Locale('en')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(strings.dataAndStorage),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.favorite_outline),
                          title: Text(strings.favorites),
                          subtitle: Text(strings.savedFavoritesCount(favCount)),
                          trailing: favCount > 0
                              ? IconButton(
                                  tooltip: strings.clearAll,
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  onPressed: () =>
                                      _confirmClearFavorites(context),
                                )
                              : null,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.category_outlined),
                          title: Text(strings.categories),
                          subtitle:
                              Text(strings.savedCategoriesCount(catCount)),
                          trailing: IconButton(
                            tooltip: strings.resetCategories,
                            icon: const Icon(Icons.restore),
                            onPressed: () => _resetCategories(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionHeader(strings.about),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.newspaper_rounded),
                          title: Text(strings.appName),
                          subtitle: Text(strings.appTagline),
                          trailing: Text(
                            '1.0.0',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.public),
                          title: Text(strings.newsSource),
                          subtitle: const Text('GNews API v4'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      child: ListTile(
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: selected ? scheme.primary : scheme.outline,
        ),
        onTap: onTap,
      ),
    );
  }
}
