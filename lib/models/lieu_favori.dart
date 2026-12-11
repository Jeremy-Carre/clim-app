class LieuFavori {
  final String nom;
  final double latitude;
  final double longitude;

  const LieuFavori({
    required this.nom,
    required this.latitude,
    required this.longitude,
  });

  // lieu transformé en données sauvegardables
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // données sauvegardées en lieu
  factory LieuFavori.fromJson(Map<String, dynamic> json) {
    return LieuFavori(
      nom: json['nom'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}