import 'dart:convert';

/// Usada com `compute` no main
PokeHub parsePokeHub(String body) {
  final Map<String, dynamic> map = jsonDecode(body);
  return PokeHub.fromJson(map);
}

class PokeHub {
  final List<Pokemon> pokemon;
  PokeHub({required this.pokemon});

  factory PokeHub.fromJson(Map<String, dynamic> j) => PokeHub(
    pokemon: (j['pokemon'] as List)
        .map((e) => Pokemon.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class Pokemon {
  final int id;
  /// era `num` no JSON; aqui usamos outro nome para não colidir com o tipo `num` do Dart
  final String code;
  final String name;
  final String img;
  final List<String> type;
  final String height;
  final String weight;
  final String candy;
  final int? candyCount;
  final String egg;                 // no JSON é string
  final double spawnChance;
  final double avgSpawns;
  final String spawnTime;
  final List<double>? multipliers;  // pode ser null
  final List<String> weaknesses;
  final List<Evolution>? nextEvolution;
  final List<Evolution>? prevEvolution;

  Pokemon({
    required this.id,
    required this.code,
    required this.name,
    required this.img,
    required this.type,
    required this.height,
    required this.weight,
    required this.candy,
    this.candyCount,
    required this.egg,
    required this.spawnChance,
    required this.avgSpawns,
    required this.spawnTime,
    this.multipliers,
    required this.weaknesses,
    this.nextEvolution,
    this.prevEvolution,
  });

  factory Pokemon.fromJson(Map<String, dynamic> j) => Pokemon(
    id: j['id'] is int ? j['id'] as int : int.parse(j['id'].toString()),
    code: j['num'] as String, // <- vem do JSON "num"
    name: j['name'] as String,
    img: j['img'] as String,
    type: (j['type'] as List).map((e) => e.toString()).toList(),
    height: j['height'] as String,
    weight: j['weight'] as String,
    candy: j['candy'] as String,
    candyCount: _asInt(j['candy_count']),
    egg: j['egg'] as String,
    spawnChance: _asDouble(j['spawn_chance']),
    avgSpawns: _asDouble(j['avg_spawns']),
    spawnTime: j['spawn_time'] as String,
    multipliers:
    (j['multipliers'] as List?)?.map((e) => _asDouble(e)).toList(),
    weaknesses:
    (j['weaknesses'] as List).map((e) => e.toString()).toList(),
    nextEvolution: (j['next_evolution'] as List?)
        ?.map((e) => Evolution.fromJson(e as Map<String, dynamic>))
        .toList(),
    prevEvolution: (j['prev_evolution'] as List?)
        ?.map((e) => Evolution.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

class Evolution {
  final String num;
  final String name;

  Evolution({required this.num, required this.name});

  factory Evolution.fromJson(Map<String, dynamic> j) =>
      Evolution(num: j['num'] as String, name: j['name'] as String);
}

/* --------- helpers --------- */

double _asDouble(dynamic v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0.0;
}

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is double) return v.toInt();
  return int.tryParse(v.toString());
}
