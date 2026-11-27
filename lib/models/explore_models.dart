class GhibliCharacter {
  const GhibliCharacter({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.eyeColor,
    required this.hairColor,
    required this.filmUrls,
  });

  final String id;
  final String name;
  final String gender;
  final String age;
  final String eyeColor;
  final String hairColor;
  final List<String> filmUrls;

  factory GhibliCharacter.fromJson(Map<String, dynamic> json) {
    String value(String key) => json[key]?.toString().trim() ?? '';
    final id = value('id');
    final name = value('name');
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('Karakter tidak memiliki ID atau nama.');
    }
    final rawFilms = json['films'];
    final filmUrls = rawFilms is List
        ? rawFilms
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];
    return GhibliCharacter(
      id: id,
      name: name,
      gender: value('gender'),
      age: value('age'),
      eyeColor: value('eye_color'),
      hairColor: value('hair_color'),
      filmUrls: filmUrls,
    );
  }
}

class GhibliLocation {
  const GhibliLocation({
    required this.id,
    required this.name,
    required this.climate,
    required this.terrain,
    required this.surfaceWater,
    required this.filmUrls,
  });

  final String id;
  final String name;
  final String climate;
  final String terrain;
  final String surfaceWater;
  final List<String> filmUrls;

  factory GhibliLocation.fromJson(Map<String, dynamic> json) {
    String value(String key) => json[key]?.toString().trim() ?? '';
    final id = value('id');
    final name = value('name');
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('Lokasi tidak memiliki ID atau nama.');
    }
    final rawFilms = json['films'];
    final filmUrls = rawFilms is List
        ? rawFilms
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];
    return GhibliLocation(
      id: id,
      name: name,
      climate: value('climate'),
      terrain: value('terrain'),
      surfaceWater: value('surface_water'),
      filmUrls: filmUrls,
    );
  }
}
