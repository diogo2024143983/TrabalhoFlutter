# Relatório técnico — secções: persistência, multilingue, orientação e acessibilidade

> Rascunho para integrar no relatório final (PDF), em complemento de `docs/relatorio_arquitetura_api.md`.

## 1. Persistência de dados (`SharedPreferences`)

Para cumprir o requisito de persistência local entre sessões sem necessidade de autenticação ou backend externo, foi utilizado o pacote `shared_preferences` para armazenar três conjuntos de informação, todos carregados em `main()` antes do `runApp`:

- **Favoritos (`PrefsFavoritesRepository` em `lib/services/favorites_repository.dart`):**
  - Os artigos favoritos são serializados para JSON através de `Article.toJson()` e guardados sob a chave `ufetch_favorites_v1`.
  - Cada notícia guarda todos os campos de texto (`id`, `title`, `description`, `content`, `url`, `imageUrl`, `sourceName`, `sourceUrl`, `author`, `publishedAt` e `language`), garantindo que pode ser consultada nos Favoritos mesmo que deixe de estar disponível na API ou sem ligação à Internet.
  - A classe estende `ChangeNotifier`, permitindo que o `ArticleDetailScreen` e o `FavoritesScreen` se atualizem automaticamente via `ListenableBuilder`. Em caso de erro ao gravar, o estado em memória é revertido; ao carregar, entradas JSON malformadas são ignoradas sem provocar falhas.

- **Lista de categorias (`PrefsCategoriesRepository` em `lib/services/categories_repository.dart`):**
  - A lista de `NewsCategory` é persistida em JSON sob a chave `ufetch_categories_v1` com `NewsCategory.toJson()` / `NewsCategory.fromJson()`.
  - No primeiro arranque da aplicação, é gravada e carregada a lista padrão (`NewsCategory.defaults`), podendo ser reposta a qualquer momento a partir das Configurações.

- **Preferência de idioma (`LocaleService` em `lib/services/locale_service.dart`):**
  - Guarda o código do idioma selecionado manualmente (`pt` ou `en`) sob a chave `ufetch_locale_v1`, ou remove a chave quando o utilizador escolhe seguir o idioma do dispositivo (`null`).

## 2. Suporte multilingue (PT e EN)

- **Configuração e idioma inicial:** A aplicação declara suporte para `Locale('pt')` e `Locale('en')` com `flutter_localizations` (`GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations` e `GlobalCupertinoLocalizations`). Quando não existe preferência guardada, o `localeResolutionCallback` em `lib/main.dart` seleciona Português se o dispositivo estiver em `pt`, ou Inglês nos restantes casos.
- **Alteração manual e atualização imediata:** No ecrã de Configurações (`SettingsScreen`), o utilizador pode escolher entre *Idioma do dispositivo*, *Português* ou *Inglês*. A seleção persiste imediatamente através do `LocaleService` e chama `onLocaleChanged`, reconstruindo o `MaterialApp` com o novo `Locale` e fazendo os ecrãs de notícias recarregarem os dados da API no idioma escolhido.
- **Strings centralizadas:** Todos os textos da interface, nomes de categorias, mensagens de erro e confirmações encontram-se centralizados em `AppStrings` (`lib/utils/app_strings.dart`), evitando texto fixo espalhado pelos widgets.

## 3. Ecrãs de Favoritos e Configurações, orientação e acessibilidade

- **Favoritos (`lib/screens/favorites_screen.dart`):**
  - Apresenta as notícias guardadas do mais recente para o mais antigo, ou uma vista informativa quando a lista está vazia.
  - Cada item permite abrir o detalhe (`ArticleDetailScreen.open`) ou remover diretamente com um botão dedicado e feedback em `SnackBar`, existindo ainda uma ação de *Limpar tudo* na barra superior com diálogo de confirmação.
  - **Orientação (*Portrait* e *Landscape*):** Em *portrait* apresenta uma lista de 1 coluna (`ListView`); a partir de `700 px` de largura (*landscape*) adapta-se para uma grelha de 2 colunas (`GridView`), ajustando a altura dos cartões ao fator de escala de texto do sistema (`MediaQuery.textScalerOf`).

- **Configurações (`lib/screens/settings_screen.dart`):**
  - Organizado em três secções: *Idioma da aplicação*, *Dados guardados* (contagem em tempo real de favoritos e categorias, com ações para limpar favoritos e repor categorias padrão) e *Sobre* (nome, versão e fonte da API).
  - O conteúdo está envolvido num `ListView` centrado com largura máxima de `700 px` (`ConstrainedBox`), mantendo boa legibilidade tanto em *portrait* como em *landscape* e evitando cortes com fontes grandes.

- **Acessibilidade:**
  - Cabeçalhos de secção marcados com `Semantics(header: true)`.
  - Opções de idioma com `Semantics(inMutuallyExclusiveGroup: true, selected: ...)`.
  - Botões de ação com `tooltip` descritivo (remover favorito, limpar tudo, repor categorias) e contraste garantido pelo tema Material 3 (`ColorScheme.fromSeed`).

## 4. Testes automatizados

Foram adicionados testes dedicados em `test/`:

- `test/favorites_test.dart`: valida a persistência entre instâncias do `PrefsFavoritesRepository`, a prevenção de duplicados, remoção, limpeza total, tolerância a JSON corrompido e a interação no `FavoritesScreen`.
- `test/categories_and_settings_test.dart`: valida a persistência inicial e alterações no `PrefsCategoriesRepository`, a gravação/limpeza de idioma no `LocaleService` e a troca imediata de idioma na interface do `SettingsScreen`.

## 5. Dificuldades encontradas, limitações e melhorias futuras

- **Dificuldades:** Configuração inicial da toolchain Android (instalação de `cmdline-tools`, NDK e emparelhamento por depuração sem fios) e tratamento defensivo na leitura/escrita de JSON para que dados inválidos nunca provoquem falhas no arranque.
- **Limitações:** A persistência em `SharedPreferences` é estritamente local ao dispositivo (não sincroniza entre equipamentos); as imagens dos favoritos não são guardadas em ficheiro local, pelo que em modo offline é apresentado o placeholder caso não estejam em cache; o utilizador pode guardar e repor a lista de categorias, mas não existe ainda interface para adicionar/reordenar categorias manualmente.
- **Oportunidades de melhoria:** Sincronização na cloud com Firebase Firestore, migração futura das traduções para ficheiros `.arb` (`flutter gen-l10n`) caso o projeto escale para mais idiomas, e cache local de imagens para leitura totalmente offline dos favoritos.
