import 'package:material_ui/material_ui.dart';

import '../utils/app_strings.dart';

/// Campo de pesquisa com botão para limpar.
class NewsSearchField extends StatelessWidget {
  const NewsSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return TextField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: strings.clear,
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.clear();
                    onSubmitted('');
                  },
                ),
        ),
      ),
    );
  }
}
