import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_fetch/models/news_category.dart';
import 'package:u_fetch/screens/settings_screen.dart';
import 'package:u_fetch/services/categories_repository.dart';
import 'package:u_fetch/services/favorites_repository.dart';
import 'package:u_fetch/services/locale_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PrefsCategoriesRepository guarda defaults no arranque e persiste alterações',
      () async {
    final repo1 = PrefsCategoriesRepository();
    await repo1.load();
    expect(repo1.categories, equals(NewsCategory.defaults));

    const custom = [NewsCategory('sports'), NewsCategory('technology')];
    await repo1.save(custom);
    expect(repo1.categories, equals(custom));

    final repo2 = PrefsCategoriesRepository();
    await repo2.load();
    expect(repo2.categories, equals(custom));

    await repo2.resetToDefaults();
    expect(repo2.categories, equals(NewsCategory.defaults));
  });

  test('LocaleService persiste e limpa preferência de idioma', () async {
    final service1 = LocaleService();
    expect(await service1.load(), isNull);

    await service1.setLocale(const Locale('pt'));
    expect(service1.locale, const Locale('pt'));

    final service2 = LocaleService();
    expect(await service2.load(), const Locale('pt'));

    await service2.setLocale(const Locale('en'));
    expect(service2.locale, const Locale('en'));

    await service2.setLocale(null);
    expect(service2.locale, isNull);
    expect(await LocaleService().load(), isNull);
  });

  testWidgets('SettingsScreen permite escolher idioma e atualiza a interface',
      (tester) async {
    final localeSvc = LocaleService();
    final favRepo = InMemoryFavoritesRepository();
    final catRepo = PrefsCategoriesRepository();
    await catRepo.load();

    Locale? activeLocale = const Locale('pt');

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => MaterialApp(
          locale: activeLocale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('pt'), Locale('en')],
          home: SettingsScreen(
            localeService: localeSvc,
            favoritesRepository: favRepo,
            categoriesRepository: catRepo,
            onLocaleChanged: (next) async {
              await localeSvc.setLocale(next);
              setState(() => activeLocale = next ?? const Locale('pt'));
            },
          ),
        ),
      ),
    );

    expect(find.text('Configurações'), findsOneWidget);
    expect(find.text('Idioma da aplicação'), findsWidgets);

    await tester.tap(find.text('Inglês'));
    await tester.pumpAndSettle();

    expect(localeSvc.locale, const Locale('en'));
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('App language'), findsWidgets);
  });
}
