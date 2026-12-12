import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/temperature_annuelle.dart';

class NasaService {
  static final Map<String, List<TemperatureAnnuelle>> _cacheTemperatures = {};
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
}
