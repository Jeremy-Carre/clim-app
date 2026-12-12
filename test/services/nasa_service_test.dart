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
}
