import 'package:flutter/material.dart';
import 'package:pokeapp/pokemon.dart';

class DexPage extends StatelessWidget {
  final Pokemon pokemon;
  final List<Pokemon> allPokemon;

  const DexPage({
    super.key,
    required this.pokemon,
    required this.allPokemon,
  });

  Pokemon? _byCode(String code) {
    try {
      return allPokemon.firstWhere((p) => p.code == code);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String primaryType =
    pokemon.type.isNotEmpty ? pokemon.type.first : 'unknown';
    final MaterialColor theme = _typeColor(primaryType);
    final Color appBarColor = theme.shade700;
    final Color gradTop = theme.shade600;
    final Color gradBottom = theme.shade400;

    return PopScope(
      canPop: false, // intercepta o back
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.of(context).popUntil((r) => r.isFirst); // volta pro grid
      },
      child: Scaffold(
        backgroundColor: appBarColor,
        appBar: AppBar(
          title: Text(pokemon.name),
          backgroundColor: appBarColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          leading: BackButton(
            onPressed: () =>
                Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ),
        body: Container(
          // fundo por tipo (gradiente)
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [gradTop, gradBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 24,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 24),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Card branco
                          Container(
                            margin: const EdgeInsets.only(top: 90),
                            padding:
                            const EdgeInsets.fromLTRB(16, 110, 16, 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  pokemon.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Height: ${pokemon.height}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade800),
                                ),
                                Text(
                                  'Weight: ${pokemon.weight}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.grey.shade800),
                                ),
                                const SizedBox(height: 16),

                                const _SectionTitle('Types'),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  alignment: WrapAlignment.center,
                                  children: pokemon.type
                                      .map(
                                        (t) => Chip(
                                      label: Text(t),
                                      backgroundColor:
                                      _typeColor(t).shade400,
                                      labelStyle: const TextStyle(
                                          color: Colors.white),
                                    ),
                                  )
                                      .toList(),
                                ),
                                const SizedBox(height: 16),

                                if (pokemon.weaknesses.isNotEmpty) ...[
                                  const _SectionTitle('Weakness'),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    alignment: WrapAlignment.center,
                                    children: pokemon.weaknesses
                                        .map(
                                          (w) => Chip(
                                        label: Text(w),
                                        backgroundColor:
                                        Colors.red.shade400,
                                        labelStyle: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    )
                                        .toList(),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                if (pokemon.prevEvolution?.isNotEmpty ??
                                    false) ...[
                                  const _SectionTitle('Previous Evolution'),
                                  _evoWrap(context,
                                      pokemon.prevEvolution!, Colors.blueGrey),
                                  const SizedBox(height: 16),
                                ],

                                if (pokemon.nextEvolution?.isNotEmpty ??
                                    false) ...[
                                  const _SectionTitle('Next Evolution'),
                                  _evoWrap(context,
                                      pokemon.nextEvolution!, Colors.green),
                                ],
                              ],
                            ),
                          ),

                          // Imagem (Hero) acima do card
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Hero(
                              tag: 'img-${pokemon.code}',
                              child: SizedBox(
                                height: 160,
                                child: Image.network(
                                  pokemon.img,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image,
                                    size: 72,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Chips de evolução clicáveis (com avatar) e navegação por pushReplacement
  Wrap _evoWrap(
      BuildContext context,
      List<Evolution> list,
      MaterialColor color,
      ) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: list.map((evo) {
        final target = _byCode(evo.num);
        return ActionChip(
          avatar: CircleAvatar(
            backgroundColor: color.shade200,
            child: target == null
                ? const Icon(Icons.catching_pokemon,
                size: 18, color: Colors.white)
                : ClipOval(
              child: Image.network(
                target.img,
                width: 24,
                height: 24,
                fit: BoxFit.cover,
              ),
            ),
          ),
          label: Text(evo.name),
          backgroundColor: color.shade500,
          labelStyle: const TextStyle(color: Colors.white),
          onPressed: target == null
              ? null
              : () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => DexPage(
                  pokemon: target,
                  allPokemon: allPokemon,
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  // Paleta por tipo
  static MaterialColor _typeColor(String t) {
    switch (t.toLowerCase()) {
      case 'grass':
        return Colors.green;
      case 'fire':
        return Colors.red;
      case 'water':
        return Colors.blue;
      case 'bug':
        return Colors.lightGreen;
      case 'poison':
        return Colors.purple;
      case 'electric':
        return Colors.amber;
      case 'ground':
        return Colors.brown;
      case 'fighting':
        return Colors.orange;
      case 'psychic':
        return Colors.pink;
      case 'rock':
        return Colors.grey;
      case 'ghost':
        return Colors.indigo;
      case 'ice':
        return Colors.cyan;
      case 'dragon':
        return Colors.deepPurple;
      case 'fairy':
        return Colors.pink;
      case 'dark':
        return Colors.blueGrey;
      case 'steel':
        return Colors.blueGrey;
      case 'flying':
        return Colors.deepPurple;
      default:
        return Colors.blueGrey;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
