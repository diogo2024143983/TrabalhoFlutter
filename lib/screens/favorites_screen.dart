import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import '../widgets/state_views.dart';

/// TODO(colega): lista de favoritos.
/// Usar `favoritesRepository` (services/service_locator.dart) com um
/// `ListenableBuilder` para atualizar automaticamente, e `ArticleCard` +
/// `ArticleDetailScreen.open(context, article)` para abrir o detalhe.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.favorites)),
      body: MessageView(
        icon: Icons.favorite_border,
        message: strings.inDevelopment,
      ),
    );
  }
}
