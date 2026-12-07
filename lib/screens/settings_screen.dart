import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';
import '../widgets/state_views.dart';

/// TODO(colega): configurações e escolha de idioma.
/// Chamar `onLocaleChanged(const Locale('pt'))` / `Locale('en')` para mudar
/// o idioma (ou `null` para seguir o dispositivo) e guardar a preferência.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onLocaleChanged});

  final ValueChanged<Locale?> onLocaleChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: MessageView(
        icon: Icons.settings_outlined,
        message: strings.inDevelopment,
      ),
    );
  }
}
