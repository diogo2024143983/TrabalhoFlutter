/// A chave NÃO está no código-fonte: é passada na compilação com
/// `flutter run --dart-define-from-file=env.json` (ver README).
class ApiConfig {
  static const gnewsApiKey = String.fromEnvironment('GNEWS_API_KEY');
}
