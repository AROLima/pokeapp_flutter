# PokeApp

Grid de Pokémon com **dex detalhada**, **cores dinâmicas por tipo** e **navegação suave**.  
Dados consumidos da Pokédex pública (JSON) hospedada no GitHub.

> Feito para estudar: **fetch HTTP**, **parse de JSON**, **estado e navegação** no Flutter — 

---

## ✨ Funcionalidades

- 📡 **Fetch HTTP** da Pokédex:
    - `https://raw.githubusercontent.com/Biuni/PokemonGO-Pokedex/master/pokedex.json`
- 🧩 **Grid** (2 colunas) com cards e imagem (Hero)
- 📖 **Dex Page**:
    - Fundo **dinâmico** por tipo (gradiente)
    - Chips de **Types** e **Weakness**
    - **Evoluções clicáveis** (com avatar) que navegam para a dex da evolução
- 🔙 **Voltar sempre para a lista** (intercepta back físico e AppBar)
- ♻️ Botão de **refresh** para recarregar dados

---

## 🗂 Estrutura (simplificada)

```
lib/
  main.dart          # Grid + fetch + navegação
  pokemon.dart       # Models (PokeHub, Pokemon, Evolution) + parse helpers
  dex_page.dart      # Tela de detalhes (Dex) com cores por tipo
android/
  app/src/main/AndroidManifest.xml  # Permissão de rede + back callback Android 13+
```

---

## ⚙️ Requisitos

- Flutter 3.x+
- Dart 3.x+
- Dependência:
    - `http` (para requisições)

No `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0 # ou mais recente
```

---


## 🌐 Fetch (o fluxo)

1. Defina a URL como `Uri`
2. Faça a requisição: `await http.get(uri)`
3. Cheque `statusCode`
4. `jsonDecode(res.body)`
5. Converta para modelos (`PokeHub.fromJson`)
6. Salve no estado (`setState`) para atualizar a UI
7. Trate erros (HTTP/parse/rede)

Trecho essencial (em `main.dart`):

```dart
final Uri url = Uri.parse(
  'https://raw.githubusercontent.com/Biuni/PokemonGO-Pokedex/master/pokedex.json',
);

Future<void> fetchData() async {
  setState(() { loading = true; error = null; });
  try {
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      setState(() { hub = PokeHub.fromJson(map); });
    } else {
      setState(() { error = 'HTTP ${res.statusCode}: ${res.reasonPhrase}'; });
    }
  } catch (e) {
    setState(() { error = 'Falha de rede/parse: $e'; });
  } finally {
    if (mounted) setState(() { loading = false; });
  }
}
```

**Onde chamar?**  
No `initState()` (carrega ao abrir a tela) ou em um botão (ex.: FAB de “refresh”).
> Hot reload **não** religa o `initState`. Para recarregar depois de um hot reload, chame `fetchData()` (o FAB já resolve).

---

## 🎨 Dex Page (design e back)

- **Gradiente** pelo *tipo principal* do Pokémon (ex.: `fire` → tons de vermelho)
- **Hero** na imagem
- **Chips** para types/weakness/evoluções
- Ao tocar numa **evolução**, usa `Navigator.pushReplacement` para trocar a página atual
- **Back sempre volta pro grid**:
    - Usa `PopScope` para interceptar o back (hardware e AppBar)
    - `Navigator.of(context).popUntil((r) => r.isFirst)`

## 📦 Models (resumo)

- `Pokemon.code` mapeia o campo JSON `num` (evita conflito com o tipo `num` do Dart)
- `type`, `weaknesses`, `egg` são **strings** no JSON

```dart
class Pokemon {
  final int id;
  final String code;        // JSON: "num"
  final String name;
  final String img;
  final List<String> type;
  final String height;
  final String weight;
  final String candy;
  final int? candyCount;
  final String egg;
  final double spawnChance;
  final double avgSpawns;
  final String spawnTime;
  final List<double>? multipliers;
  final List<String> weaknesses;
  final List<Evolution>? nextEvolution;
  final List<Evolution>? prevEvolution;
  // factory fromJson(...) ...
}
```
---
## 🧭 Roadmap (ideias)

- 🔍 Busca por nome/tipo
- ⭐ Favoritos (local storage)
- 📱 Layout responsivo para tablets
- 🌓 Tema dark completo (cards e chips também)


---

## 🐞 Dicas de debug

- Prefira `debugPrint` em vez de `print` (não trunca)
- Se a dex não abrir pela evolução, confira se você está passando `allPokemon` para a `DexPage`
- Em HTTP local no emulador Android: use `10.0.2.2` no lugar de `localhost`

---
