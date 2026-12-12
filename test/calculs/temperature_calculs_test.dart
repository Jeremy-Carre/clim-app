import 'package:flutter_test/flutter_test.dart';
import 'package:climapp/calculs/temperature_calculs.dart';
import 'package:climapp/models/temperature_annuelle.dart';

void main() {
  group('calculerMoyenne', () {
    test('Calcule correctement la moyenne', () {
      final temperatures = [
        TemperatureAnnuelle(annee: 1981, temperature: 10),
        TemperatureAnnuelle(annee: 1982, temperature: 12),
        TemperatureAnnuelle(annee: 1983, temperature: 14),
      ];

      final resultat = calculerMoyenne(temperatures);
      expect(resultat, closeTo(12.0, 0.001));
    });

    test('Retourne 0 pour une liste vide', () {
      expect(calculerMoyenne([]), 0);
    });
  });
  group('calculerRechauffement', () {
    test('Calcule correctement le réchauffement', () {
      final temperatures = List.generate(
        20,
        (i) => TemperatureAnnuelle(
          annee: 1981 + i,
          temperature: i < 10 ? 10.0 : 12.0,
        ),
      );

      final resultat = calculerRechauffement(temperatures);

      expect(resultat, closeTo(2.0, 0.001));
    });

    test('Retourne 0 si moins de 20 années', () {
      final temperatures = List.generate(
        15,
        (i) => TemperatureAnnuelle(annee: 1981 + i, temperature: 10.0),
      );

      expect(calculerRechauffement(temperatures), 0);
    });
  });
  group('calculerPente', () {
    test('Calcule correctement une pente positive', () {
      final temperatures = [
        TemperatureAnnuelle(annee: 1981, temperature: 10),
        TemperatureAnnuelle(annee: 1982, temperature: 12),
        TemperatureAnnuelle(annee: 1983, temperature: 14),
      ];

      expect(calculerPente(temperatures), closeTo(2.0, 0.001));
    });

    test('Retourne 0 pour une température constante', () {
      final temperatures = [
        TemperatureAnnuelle(annee: 1981, temperature: 10),
        TemperatureAnnuelle(annee: 1982, temperature: 10),
        TemperatureAnnuelle(annee: 1983, temperature: 10),
      ];

      expect(calculerPente(temperatures), closeTo(0.0, 0.001));
    });

    test('Retourne 0 pour une liste vide', () {
      expect(calculerPente([]), 0);
    });
  });
  group('calculerOrdonneeOrigine', () {
    test('Calcule correctement l’ordonnée à l’origine', () {
      final temperatures = [
        TemperatureAnnuelle(annee: 1, temperature: 10),
        TemperatureAnnuelle(annee: 2, temperature: 12),
        TemperatureAnnuelle(annee: 3, temperature: 14),
      ];

      expect(calculerOrdonneeOrigine(temperatures), closeTo(8.0, 0.001));
    });

    test('Retourne 0 pour une liste vide', () {
      expect(calculerOrdonneeOrigine([]), 0);
    });
  });
}
