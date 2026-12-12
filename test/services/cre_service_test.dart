import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:climapp/services/cre_service.dart';
void main() {
  test('Récupération du tarif TTC en vigueur', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'DATE_DEBUT': '2020-01-01',
              'DATE_FIN': null,
              'P_SOUSCRITE': 6,
              'PART_VARIABLE_TTC': 0.2001,
            },
          ],
        }),
        200,
      );
    });

    final service = CreService(client: client);

    expect(await service.recupererTarifElectricite(), 0.2001);
  });
  test('Erreur HTTP de la CRE', () async {
    final client = MockClient((request) async {
      return http.Response('', 500);
    });

    final service = CreService(client: client);

    await expectLater(service.recupererTarifElectricite(), throwsException);
  });
  test('Aucun tarif disponible', () async {
    final client = MockClient((request) async {
      return http.Response(jsonEncode({'data': []}), 200);
    });

    final service = CreService(client: client);

    await expectLater(service.recupererTarifElectricite(), throwsException);
  });
  test('Sélection du tarif actuellement valide', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': [
            {
              'DATE_DEBUT': '2100-01-01',
              'DATE_FIN': null,
              'PART_VARIABLE_TTC': 0.30,
            },
            {
              'DATE_DEBUT': '2020-01-01',
              'DATE_FIN': '2021-12-31',
              'PART_VARIABLE_TTC': 0.25,
            },
            {
              'DATE_DEBUT': '2019-01-01',
              'DATE_FIN': null,
              'PART_VARIABLE_TTC': 0.20,
            },
          ],
        }),
        200,
      );
    });

    final service = CreService(client: client);

    expect(await service.recupererTarifElectricite(), 0.20);
  });
}
