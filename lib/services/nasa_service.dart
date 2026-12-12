import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/temperature_annuelle.dart';
import '../models/ensoleillement_mensuel.dart';

class NasaService {
  static const mois = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
  static final Map<String, List<TemperatureAnnuelle>> _cacheTemperatures = {};
  static final Map<String, List<EnsoleillementMensuel>> _cacheEnsoleillement =
      {};
  //pour le mocclient

  final http.Client client;
  NasaService({http.Client? client}) : client = client ?? http.Client();

  Future<({List<TemperatureAnnuelle> temperatures, bool depuisCache})>
  recupererTemperatures({
    required double latitude,
    required double longitude,
  }) async {
    final derniereAnnee = DateTime.now().year - 1;
    final cle = '$latitude,$longitude,$derniereAnnee'; // dans un cas vraiment spicifique  le 31 decembre 2023 a 23h59 et 59 seconde l'api de la nasa ne renvoie pas les temperature de l'année 2023 donc je met -1 pour eviter ce cas spicifique

    if (_cacheTemperatures.containsKey(cle)) {
      return (temperatures: _cacheTemperatures[cle]!, depuisCache: true);
    }
    final url = Uri.https(
      'power.larc.nasa.gov',
      '/api/temporal/monthly/point',
      {
        'parameters': 'T2M',
        'community': 'RE',
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'start': '1981',
        'end': derniereAnnee.toString(),
        'format': 'JSON',
      },
    );

    final reponse = await client.get(url);

    if (reponse.statusCode != 200) {
      throw Exception('Erreur pendant la récupération des temperatures');
    }

    final donnees = jsonDecode(reponse.body);
    final valeurs =
        donnees['properties']['parameter']['T2M'] as Map<String, dynamic>;

    final temperatures = <TemperatureAnnuelle>[];
    valeurs.forEach((mois, valeur) {
      if (mois.endsWith('13')) {
        final annee = int.parse(mois.substring(0, 4));
        final temperature = (valeur as num).toDouble();

        if (temperature > -900) {
          temperatures.add(
            TemperatureAnnuelle(annee: annee, temperature: temperature),
          );
        }
      }
    });

    temperatures.sort((a, b) => a.annee.compareTo(b.annee));
    _cacheTemperatures[cle] = temperatures;
    return (temperatures: temperatures, depuisCache: false);
  }

  Future<({List<EnsoleillementMensuel> ensoleillements, bool depuisCache})>
  recupererEnsoleillement({
    required double latitude,
    required double longitude,
  }) async {
    final cle = '$latitude,$longitude';

    if (_cacheEnsoleillement.containsKey(cle)) {
      return (ensoleillements: _cacheEnsoleillement[cle]!, depuisCache: true);
    }

    final url = Uri.https(
      'power.larc.nasa.gov',
      '/api/temporal/climatology/point',
      {
        'parameters': 'ALLSKY_SFC_SW_DWN',
        'community': 'RE',
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'format': 'JSON',
      },
    );

    final reponse = await client.get(url);

    if (reponse.statusCode != 200) {
      throw Exception('Erreur pendant la récupération de l’ensoleillement');
    }

    final donnees = jsonDecode(reponse.body);

    final valeurs =
        donnees['properties']['parameter']['ALLSKY_SFC_SW_DWN']
            as Map<String, dynamic>;

    final ensoleillements = <EnsoleillementMensuel>[];

    for (int i = 0; i < mois.length; i++) {
      final valeur = valeurs[mois[i]];

      if (valeur is num && valeur >= 0) {
        ensoleillements.add(
          EnsoleillementMensuel(mois: i + 1, ensoleillement: valeur.toDouble()),
        );
      }
    }

    if (ensoleillements.length != 12) {
      throw Exception('Données d’ensoleillement incomplètes');
    }

    _cacheEnsoleillement[cle] = ensoleillements;

    return (ensoleillements: ensoleillements, depuisCache: false);
  }
}
