# Relatório técnico — secções: arquitetura, API e obtenção de dados

> Rascunho para integrar no relatório final (PDF).

## 1. Descrição geral

A U-Fetch é uma aplicação Flutter para consultar notícias de várias áreas temáticas. As notícias são obtidas em tempo real a partir da API REST GNews. A aplicação tem:

- um ecrã inicial com as notícias em destaque e as mais recentes;
- uma lista de categorias, cada uma com as suas notícias;
- pesquisa por palavras-chave com filtro de idioma;
- o detalhe de cada notícia;
- uma secção de favoritos;
- uma secção de configurações, onde é possível escolher Português ou Inglês.

## 2. Arquitetura e organização do projeto

O código em `lib/` está dividido por responsabilidade, seguindo a estrutura apresentada nas aulas:

| Pasta | Responsabilidade |
|---|---|
| `models/` | Classes de dados: `Article` (notícia) e `NewsCategory` (categoria). |
| `services/` | Comunicação externa e persistência: `NewsService` (API REST), `NewsException` (erros), `FavoritesRepository` (favoritos) e `service_locator.dart` (instâncias partilhadas). |
| `screens/` | Ecrãs da aplicação. |
| `widgets/` | Componentes reutilizáveis: cartões de notícia, imagem com placeholder, lista responsiva, vistas de carregamento/erro/vazio e campo de pesquisa. |
| `utils/` | Textos PT/EN (`AppStrings`), configuração da API e formatação de datas. |

**Gestão de estado.** Seguimos a abordagem das aulas: `StatefulWidget` + `setState`, com `FutureBuilder` para os pedidos assíncronos.

- O `Future` de cada pedido é guardado no `State`. Assim, o pedido não se repete em cada `build`.
- Para atualizar a lista, basta trocar o `Future` dentro de `setState`.
- Os favoritos são partilhados por vários ecrãs. Por isso, o `FavoritesRepository` é um `ChangeNotifier` e os widgets que dele dependem usam `ListenableBuilder`. Quando um favorito muda, o ícone do detalhe e a lista de favoritos atualizam-se sozinhos.

**Navegação.**

- `MainShell` tem uma `BottomNavigationBar` com quatro separadores: Início, Categorias, Favoritos e Configurações.
- Os separadores ficam dentro de um `IndexedStack`, por isso cada um mantém o seu estado (posição da lista, pesquisa) quando o utilizador troca de separador.
- Os outros ecrãs (notícias de uma categoria, pesquisa e detalhe) abrem com `Navigator.push`. Os dados passam pelo construtor do ecrã de destino, que é a forma recomendada nas aulas porque o compilador verifica os tipos.

**Separação de responsabilidades.** Os ecrãs nunca fazem pedidos HTTP diretamente: chamam o `NewsService`, que devolve objetos `Article`. Também não sabem como os favoritos são guardados: usam apenas a interface `FavoritesRepository`. Para trocar a forma de guardar (por exemplo, de SharedPreferences para Firestore) basta mudar uma linha em `service_locator.dart`.

## 3. API utilizada e obtenção/processamento de dados

**API.** [GNews v4](https://gnews.io/docs/v4). Usamos dois endpoints:

- `GET /api/v4/top-headlines?category=&lang=&q=&max=`: notícias principais de uma categoria, opcionalmente filtradas por palavra-chave. Serve a Home e a lista de cada categoria.
- `GET /api/v4/search?q=&lang=&sortby=publishedAt&max=`: pesquisa por palavras-chave, das mais recentes para as mais antigas.

As categorias da aplicação (Geral, Mundo, Nacional, Economia, Tecnologia, Cultura e Entretenimento, Desporto, Ciência, Saúde) correspondem aos valores aceites pelo parâmetro `category`. O idioma dos pedidos acompanha o idioma da aplicação. Na pesquisa, o utilizador pode escolher outro idioma ou "Todos".

**Chave da API.** A chave não está no código-fonte:

- é lida com `String.fromEnvironment('GNEWS_API_KEY')`;
- é passada na compilação com `--dart-define-from-file=env.json`;
- o `env.json` está no `.gitignore`. No repositório só existe o modelo `env.example.json`.

**Pedido HTTP.** O `NewsService` usa o pacote `http`:

1. constrói o URL com `Uri.https`, para que os parâmetros fiquem corretamente codificados;
2. faz o pedido com um limite de tempo de 15 segundos;
3. converte o corpo de UTF-8 explicitamente, para os acentos aparecerem corretamente.

**Conversão para objetos Dart.** `Article.fromGNews` converte cada notícia do JSON e tolera campos que faltem ou venham nulos. Cada notícia fica com: `id`, `title`, `description`, `content`, `url`, `image`, nome e URL da fonte, `author` (quando existe) e `publishedAt` (convertido para `DateTime`). Algumas regras:

- se a API não devolver `id`, o URL da notícia passa a ser o identificador;
- notícias sem título ou sem URL são descartadas;
- a GNews corta o `content` e acrescenta a marca `"... [N chars]"`. A aplicação retira essa marca e, nesses casos, avisa no detalhe que o conteúdo integral só está na fonte original, com um botão para abrir a notícia.

`Article.toJson`/`fromJson` guardam a notícia com todos os campos de texto. Assim, um favorito continua a poder ser mostrado mesmo que a notícia já não exista na API.

**Tratamento de erros.** Qualquer falha é convertida numa `NewsException` com um tipo. O ecrã mostra uma mensagem traduzida e um botão "Tentar novamente", e a aplicação nunca termina de forma inesperada.

| Situação | Tipo |
|---|---|
| Chave não configurada | `missingApiKey` |
| Sem Internet (`SocketException`/`ClientException`) | `noConnection` |
| Timeout | `timeout` |
| HTTP 400 (pesquisa inválida) | `badRequest` |
| HTTP 401/403 | `unauthorized` |
| HTTP 429 (limite diário) | `rateLimited` |
| HTTP 5xx | `server` |
| JSON malformado ou estrutura inesperada | `invalidResponse` |

Uma lista vazia não é tratada como erro: aparece a mensagem "Não foram encontradas notícias…".

**Desempenho e limites.** O plano gratuito da GNews permite 100 pedidos por dia e no máximo 10 notícias por pedido. Para poupar pedidos:

- a Home usa um único pedido: as primeiras 4 notícias ficam em destaque e as restantes aparecem, ordenadas por data, como recentes;
- só se faz um novo pedido quando o utilizador atualiza a lista, pesquisa ou muda de idioma;
- as imagens são carregadas com `Image.network`. Se uma imagem falhar ou não existir, aparece um placeholder.

## 4. Interface, orientação e acessibilidade (ecrãs de notícias)

**Orientação e espaço disponível.**

- As listas de notícias usam uma coluna em portrait e passam a uma grelha de 2 colunas a partir de 700 px de largura.
- A grelha de categorias calcula o número de colunas a partir da largura (`LayoutBuilder`).
- O detalhe usa `OrientationBuilder`: em landscape, a imagem fica à esquerda e o texto, com scroll, à direita.

**Acessibilidade.**

- Cada cartão de notícia é lido pelo leitor de ecrã como um único botão com título, resumo, fonte e data (`Semantics`).
- As imagens são decorativas e o leitor de ecrã ignora-as.
- Os títulos de secção estão marcados como cabeçalhos.
- Os botões só com ícone têm tooltip.
- A altura da grelha acompanha o tamanho de letra escolhido no sistema.

## 5. Testes

Em `test/article_test.dart` há testes unitários para:

- a conversão do JSON da GNews e a remoção da marca de truncatura;
- o par `toJson`/`fromJson`;
- o `NewsService` com um `MockClient` (resposta válida, erro HTTP 429 e falta de chave).

## 6. Limitações e melhorias possíveis (parte de notícias)

- A GNews não fornece o autor nem o conteúdo integral no plano gratuito.
- O limite de 100 pedidos por dia pode esgotar-se durante os testes. Uma melhoria seria guardar a última resposta em cache para mostrar quando não há rede.
- Não há paginação, porque o plano gratuito devolve no máximo 10 notícias por pedido.
