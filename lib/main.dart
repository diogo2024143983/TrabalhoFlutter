import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'screens/main_shell.dart';
import 'services/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await favoritesRepository.load();
  } catch (error, stackTrace) {
    debugPrint('Não foi possível carregar os favoritos: $error\n$stackTrace');
  }

  try {
    await categoriesRepository.load();
  } catch (error, stackTrace) {
    debugPrint('Não foi possível carregar as categorias: $error\n$stackTrace');
  }

  Locale? savedLocale;
  try {
    savedLocale = await localeService.load();
  } catch (error, stackTrace) {
    debugPrint('Não foi possível carregar o idioma: $error\n$stackTrace');
  }

  runApp(UFetchApp(initialLocale: savedLocale));
}

class UFetchApp extends StatefulWidget {
  const UFetchApp({super.key, this.initialLocale});

  /// Idioma guardado pelo utilizador (null = idioma do dispositivo).
  final Locale? initialLocale;

  @override
  State<UFetchApp> createState() => _UFetchAppState();
}

class _UFetchAppState extends State<UFetchApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  void _changeLocale(Locale? locale) {
    setState(() => _locale = locale);
    localeService.setLocale(locale).catchError((Object error) {
      debugPrint('Não foi possível guardar o idioma: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1565C0);

    return MaterialApp(
      title: 'U-Fetch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      locale: _locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt'), Locale('en')],
      // Idioma inicial: o do dispositivo, se for PT; caso contrário EN.
      localeResolutionCallback: (locale, supportedLocales) =>
          locale?.languageCode.toLowerCase() == 'pt'
              ? const Locale('pt')
              : const Locale('en'),
      home: MainShell(onLocaleChanged: _changeLocale),
    );
  }
}
