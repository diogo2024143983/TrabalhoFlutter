import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Índices dos separadores da BottomNavigationBar.
abstract final class AppTab {
  static const home = 0;
  static const categories = 1;
  static const favorites = 2;
  static const settings = 3;
}

/// Estrutura principal: BottomNavigationBar com Home, Categorias,
/// Favoritos e Configurações. O IndexedStack mantém o estado de cada separador.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLocaleChanged});

  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentTab = AppTab.home;

  void _openTab(int index) => setState(() => _currentTab = index);

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: [
          HomeScreen(onOpenTab: _openTab),
          const CategoriesScreen(),
          const FavoritesScreen(),
          SettingsScreen(onLocaleChanged: widget.onLocaleChanged),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentTab,
        onTap: _openTab,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: strings.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.category_outlined),
            activeIcon: const Icon(Icons.category),
            label: strings.categories,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            activeIcon: const Icon(Icons.favorite),
            label: strings.favorites,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: strings.settings,
          ),
        ],
      ),
    );
  }
}
