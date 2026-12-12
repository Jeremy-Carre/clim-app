import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:climapp/services/nasa_service.dart';

void main() {
  group('NasaService', () {
    test('Récupère correctement les températures annuelles', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'properties': {
              'parameter': {
                'T2M': {'198113': 10.0, '198213': 12.0, '198313': 14.0},
              },
            },
          }),
          200,
        );
      });

      final service = NasaService(client: client);

      final resultat = await service.recupererTemperatures(
        latitude: 48.0,
        longitude: 2.0,
      );

      expect(resultat.temperatures.length, 3);
      expect(resultat.temperatures.first.annee, 1981);
      expect(resultat.temperatures.first.temperature, 10.0);
      expect(resultat.depuisCache, false);
    });
    test('Déclenche une exception en cas d’erreur HTTP', () async {
      final client = MockClient((request) async {
        return http.Response('Erreur serveur', 500);
      });

      final service = NasaService(client: client);

      await expectLater(
        service.recupererTemperatures(latitude: 49.0, longitude: 3.0),
        throwsException,
      );
    });
    test('Ignore les températures invalides', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'properties': {
              'parameter': {
                'T2M': {'198113': 10.0, '198213': -999.0, '198313': 14.0},
              },
            },
          }),
          200,
        );
      });

      final service = NasaService(client: client);

      final resultat = await service.recupererTemperatures(
        latitude: 50.0,
        longitude: 4.0,
      );

      expect(resultat.temperatures.length, 2);
    });
    test('Utilise le cache pour une recherche identique', () async {
      int nombreAppels = 0;

      final client = MockClient((request) async {
        nombreAppels++;

        return http.Response(
          jsonEncode({
            'properties': {
              'parameter': {
                'T2M': {'198113': 10.0},
              },
            },
          }),
          200,
        );
      });

      final service = NasaService(client: client);

      final premier = await service.recupererTemperatures(
        latitude: 51.0,
        longitude: 5.0,
      );

      final second = await service.recupererTemperatures(
        latitude: 51.0,
        longitude: 5.0,
      );

      expect(premier.depuisCache, false);
      expect(second.depuisCache, true);
      expect(nombreAppels, 1);
    });
  });
  test('Récupère correctement les données solaires', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'properties': {
            'parameter': {
              'ALLSKY_SFC_SW_DWN': {
                'JAN': 1.0,
                'FEB': 2.0,
                'MAR': 3.0,
                'APR': 4.0,
                'MAY': 5.0,
                'JUN': 6.0,
                'JUL': 6.0,
                'AUG': 5.0,
                'SEP': 4.0,
                'OCT': 3.0,
                'NOV': 2.0,
                'DEC': 1.0,
                'ANN': 3.5,
              },
            },
          },
        }),
        200,
      );
    });

    final service = NasaService(client: client);

    final resultat = await service.recupererEnsoleillement(
      latitude: 47.0,
      longitude: 1.0,
    );

    expect(resultat.ensoleillements.length, 12);
    expect(resultat.ensoleillements.first.mois, 1);
    expect(resultat.ensoleillements.last.mois, 12);
    expect(resultat.ensoleillements.first.ensoleillement, 1.0);
    expect(resultat.depuisCache, false);
  });
}
