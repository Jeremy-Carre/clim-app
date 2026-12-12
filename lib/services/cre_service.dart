import 'dart:convert';

import 'package:http/http.dart' as http;

class CreService {
  final http.Client client;

  CreService({http.Client? client}) : client = client ?? http.Client();

  Future<double> recupererTarifElectricite() async {
    final uri = Uri.https(
      'tabular-api.data.gouv.fr',
      '/api/resources/c13d05e5-9e55-4d03-bf7e-042a2ade7e49/data/',
      {
        'P_SOUSCRITE__exact': '6',
        'DATE_DEBUT__sort': 'desc',
        'page_size': '100',
      },
    );

    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erreur API CRE');
    }

    final json = jsonDecode(response.body);
    final List<dynamic> donnees = json['data'];

    final maintenant = DateTime.now();
    final aujourdhui = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );

    for (final tarif in donnees) {
      final debut = DateTime.parse(tarif['DATE_DEBUT']);

      final fin = tarif['DATE_FIN'] == null
          ? null
          : DateTime.parse(tarif['DATE_FIN']);

      if (!debut.isAfter(aujourdhui) &&
          (fin == null || !fin.isBefore(aujourdhui))) {
        return (tarif['PART_VARIABLE_TTC'] as num).toDouble();
      }
    }

    throw Exception('Aucun tarif en vigueur trouvé');
  }
}
