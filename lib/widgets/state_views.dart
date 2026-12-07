import 'package:material_ui/material_ui.dart';

import '../services/news_exception.dart';
import '../utils/app_strings.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: CircularProgressIndicator(
          semanticsLabel: AppStrings.of(context).loading,
        ),
      );
}

/// Mensagem centrada com ícone e ação opcional (vazio, erro, instruções).
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 56, color: theme.colorScheme.outline),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Apresenta um erro de forma legível, com botão "Tentar novamente".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final err = error;
    final offline = err is NewsException &&
        (err.type == NewsErrorType.noConnection ||
            err.type == NewsErrorType.timeout);

    return MessageView(
      icon: offline ? Icons.wifi_off : Icons.error_outline,
      message: strings.errorMessage(err ?? 'unknown'),
      actionLabel: strings.retry,
      onAction: onRetry,
    );
  }
}
