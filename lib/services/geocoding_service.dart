import 'dart:convert';

import 'package:http/http.dart' as http;

class GeocodingService {
  static bool _reqEncours = false;
  static final Map<String, Map<String, double>> _cacheCoordonnees = {};
  static final Map<String, String> _cacheNoms = {};

  Future<http.Response> _get(Uri url) async {
    if (_reqEncours) {
      throw Exception('Veuillez patienter avant une nouvelle recherche');
    }
    _reqEncours = true;
    try {
      return await http.get(url, headers: {'User-Agent': 'fr.climapp'});
    } finally {
      await Future.delayed(const Duration(seconds: 1));
      _reqEncours = false;
    }
  }

  Future<Map<String, double>> trouverCoordonnees(String ville) async {
    final cle = ville.trim().toLowerCase();
    if (_cacheCoordonnees.containsKey(cle)) {
      //print('Résultat récupéré depuis le cache'); juste pour le debogage je le commente
      return _cacheCoordonnees[cle]!;
    }
    final url = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': ville,
      'format': 'jsonv2',
      'limit': '1',
    });

    final reponse = await _get(url); // pour limite les apel de 1 seconde

    if (reponse.statusCode != 200) {
      throw Exception('Erreur recherche du lieu');
    }

    final resultats = jsonDecode(reponse.body) as List;

    if (resultats.isEmpty) {
      throw Exception('Lieu introuvable');
    }
    final coordonnees = {
      'latitude': double.parse(resultats[0]['lat']),
      'longitude': double.parse(resultats[0]['lon']),
    };
    _cacheCoordonnees[cle] = coordonnees;
    return coordonnees;
  }

  Future<String> trouverNomLieu(double latitude, double longitude) async {
    final cle =
        '${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}'; //  utilisateur peux jamais etre asse pricesi on pour binifier du cash je le met a 4 chiffre apres la virgule

    if (_cacheNoms.containsKey(cle)) {
      //print('Résultat récupéré depuis le cache'); juste pour le debogage je le commente
      return _cacheNoms[cle]!;
    }
    final url = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'format': 'json',
    });

    final response = await _get(url); //pour limter de une seconde

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final nom = data['display_name'] as String;
      _cacheNoms[cle] = nom;
      return nom;
    }

    throw Exception('Impossible de trouver le nom du lieu');
  }
}
