/// Turkey's seven geographical regions.
enum Region {
  marmara('marmara'),
  ege('ege'),
  akdeniz('akdeniz'),
  icAnadolu('ic_anadolu'),
  karadeniz('karadeniz'),
  dogu('dogu'),
  guneydogu('guneydogu');

  new(this.key);

  factory fromKey(String key) => values.firstWhere(
    (r) => r.key == key,
    orElse: () => throw FormatException('Unknown region "$key"'),
  );

  /// Key in the data files.
  final String key;
}

/// One of Turkey's 81 provinces (`assets/data/tr/provinces.json`).
class Province {
  const new({
    required this.id,
    required this.name,
    required this.region,
    required this.centroidLat,
    required this.centroidLon,
  });

  factory fromJson(Map<String, Object?> json) {
    final centroid = (json['centroid']! as List<Object?>).cast<num>();
    return Province(
      id: json['id']! as String,
      name: json['name']! as String,
      region: Region.fromKey(json['region']! as String),
      centroidLat: centroid[0].toDouble(),
      centroidLon: centroid[1].toDouble(),
    );
  }

  /// Two-digit plate number ("06" Ankara); also the map feature id.
  final String id;

  /// Turkish name, used in both languages.
  final String name;
  final Region region;

  /// Label point inside the province.
  final double centroidLat;
  final double centroidLon;

  int get plate => int.parse(id);
}
