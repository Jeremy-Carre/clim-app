import 'package:http/http.dart' as http;

import '../models/fire_detection.dart';

class FirmsService {
  // API KEY fournie à la compilation
  static const String _mapKey = String.fromEnvironment('MAP_KEY');

  final http.Client client;

  FirmsService({http.Client? client})
      : client = client ?? http.Client();

  // Récup les détections dans un rectangle géographique entre 2 dates
  Future<List<FireDetection>> recupererDetections({
    required DateTime dateDebut,
    required DateTime dateFin,
    required String zone,
    String source = 'VIIRS_NOAA20_SP', //'VIIRS_SNPP_NRT' problèmes detections 
  }) async {
    if (_mapKey.isEmpty) {
      throw Exception(
        'Clé NASA FIRMS absente. Configurez MAP_KEY.',
      );
    }

    if (dateFin.isBefore(dateDebut)) {
      throw Exception('La date de fin précède la date de début.');
    }

    final detections = <FireDetection>[];

    //API accepte au maximum 5 jours par requête
    var debut = DateTime(
      dateDebut.year,
      dateDebut.month,
      dateDebut.day,
    );

    final fin = DateTime(
      dateFin.year,
      dateFin.month,
      dateFin.day,
    );

    //requêtes multiple par exemple couvrir un été 
    while (!debut.isAfter(fin)) {
      final joursRestants = fin.difference(debut).inDays + 1;
      final duree = joursRestants < 5 ? joursRestants : 5;

      final url = Uri.https(
        'firms.modaps.eosdis.nasa.gov',
        '/api/area/csv/$_mapKey/$source/$zone/$duree/'
            '${_formaterDate(debut)}',
      );

      final response = await client.get(url);

    if (response.statusCode != 200) {
        throw Exception(
            'Erreur NASA FIRMS : HTTP ${response.statusCode}\n'
            'Réponse du serveur : ${response.body}',
        );
    }

      detections.addAll(_lireCsv(response.body));

      debut = debut.add(Duration(days: duree));
    }

    return detections;
  }

  String _formaterDate(DateTime date) {
    final annee = date.year.toString().padLeft(4, '0');
    final mois = date.month.toString().padLeft(2, '0');
    final jour = date.day.toString().padLeft(2, '0');

    return '$annee-$mois-$jour';
  }

  List<FireDetection> _lireCsv(String contenu) {
    final lignes = contenu
        .trim()
        .split(RegExp(r'\r?\n'));

    if (lignes.length < 2) {
      return [];
    }

    final entetes = lignes.first
        .split(',')
        .map((e) => e.trim())
        .toList();

    final resultat = <FireDetection>[];

    for (final ligne in lignes.skip(1)) {
      if (ligne.trim().isEmpty) continue;

      final valeurs = ligne.split(',');
      if (valeurs.length != entetes.length) continue;

      final donnees = <String, String>{};

      for (var i = 0; i < entetes.length; i++) {
        donnees[entetes[i]] = valeurs[i].trim();
      }

      final latitude = double.tryParse(donnees['latitude'] ?? '');
      final longitude = double.tryParse(donnees['longitude'] ?? '');
      final frp = double.tryParse(donnees['frp'] ?? '');
      final dateTexte = donnees['acq_date'];
      final heureTexte = donnees['acq_time'];

      if (latitude == null ||
          longitude == null ||
          frp == null ||
          dateTexte == null ||
          heureTexte == null) {
        continue;
      }

      final dateJour = DateTime.tryParse(dateTexte);
      final heure = int.tryParse(heureTexte.padLeft(4, '0'));

      if (dateJour == null || heure == null ||
          heure < 0 || heure > 2359 ||
          heure % 100 >= 60) {
        continue;
      }

      resultat.add(
        FireDetection(
          latitude: latitude,
          longitude: longitude,
          date: DateTime(
            dateJour.year,
            dateJour.month,
            dateJour.day,
            heure ~/ 100,
            heure % 100,
          ),
          intensite: frp,
          satellite: donnees['satellite'] ?? 'Inconnu',
          confiance: donnees['confidence'] ?? 'Inconnue',
        ),
      );
    }

    return resultat;
  }
}