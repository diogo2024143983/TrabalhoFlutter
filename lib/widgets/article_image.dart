import 'package:material_ui/material_ui.dart';

/// Imagem de uma notícia com placeholder quando não existe ou falha.
/// É decorativa para leitores de ecrã (o título já descreve a notícia).
class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) return const _Placeholder();

    return Image.network(
      imageUrl,
      fit: fit,
      excludeFromSemantics: true,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _Placeholder(showIcon: false),
      errorBuilder: (context, error, stackTrace) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.showIcon = true});

  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: showIcon
          ? Center(
              child: Icon(Icons.newspaper, color: scheme.onSurfaceVariant),
            )
          : const SizedBox.expand(),
    );
  }
}
