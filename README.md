# U-Fetch

Aplicação Flutter de notícias (Arquiteturas Móveis 2026/27), com a API REST [GNews](https://gnews.io/).

## Configuração

1. **Gerar a pasta Android** (só na primeira vez, na raiz do projeto):
   ```
   flutter create --platforms=android --project-name u_fetch .
   flutter pub get
   ```
2. **Permissão de Internet:** em `android/app/src/main/AndroidManifest.xml`, antes de `<application`, adicionar:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
3. **Chave da API:** criar uma conta em https://gnews.io, copiar `env.example.json` para `env.json` e colar lá a chave.
   O `env.json` está no `.gitignore`: a chave nunca fica no código-fonte.
4. **Executar:**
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
