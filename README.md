# U-Fetch

Aplicação Flutter de notícias (Arquiteturas Móveis 2026/27), com a API REST [GNews](https://gnews.io/).

## Configuração

Requisitos: Flutter 3.50+ (Dart 3.14) e Android SDK. O projeto inclui apenas a plataforma Android
(com a permissão `INTERNET` já configurada no `AndroidManifest.xml`).

1. **Dependências:** `flutter pub get`
2. **Chave da API:** criar uma conta em https://gnews.io, copiar `env.example.json` para `env.json` e colar lá a chave.
   O `env.json` está no `.gitignore`: a chave nunca fica no código-fonte.
3. **Executar:**
   ```
   flutter run --dart-define-from-file=env.json
   ```
   No Android Studio: *Run → Edit Configurations → Additional run args* → `--dart-define-from-file=env.json`.

## Estrutura (`lib/`)

| Pasta | Conteúdo |
|---|---|
| `models/` | `Article` (notícia, JSON da API e persistência) e `NewsCategory` |
| `services/` | `NewsService` (pedidos HTTP à GNews), `NewsException`, `FavoritesRepository`, `service_locator.dart` |
| `screens/` | Home, Categorias, Notícias por categoria, Pesquisa, Detalhe, Favoritos, Configurações, `MainShell` (BottomNavigationBar) |
| `widgets/` | Cartões de notícia, imagem com placeholder, lista responsiva, vistas de loading/erro/vazio, campo de pesquisa |
| `utils/` | `AppStrings` (PT/EN), configuração da API, formatação de datas |

## Testes

```
flutter test
```
