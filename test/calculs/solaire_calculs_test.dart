import 'package:flutter_test/flutter_test.dart';
import 'package:climapp/calculs/solaire_calculs.dart';
import 'package:climapp/models/ensoleillement_mensuel.dart';

void main() {
  group('calculerProductionMensuelle', () {
    test('Calcule correctement la production de janvier', () {
      final donnee = EnsoleillementMensuel(mois: 1, ensoleillement: 4.0);

      final resultat = calculerProductionMensuelle(donnee, 20);

      expect(resultat, closeTo(396.8, 0.001));
    });
  });
  group('calculerProductionAnnuelle', () {
    test('Calcule correctement la production annuelle', () {
      final donnees = List.generate(
        12,
        (i) => EnsoleillementMensuel(mois: i + 1, ensoleillement: 4.0),
      );

      final resultat = calculerProductionAnnuelle(donnees, 20);

      expect(resultat, closeTo(4672.0, 0.001));
    });
  });
  group('Conversions surface et puissance', () {
    test('Convertit 20 m² en 4 kWc', () {
      expect(calculerPuissanceCrete(20), closeTo(4.0, 0.001));
    });

    test('Convertit 4 kWc en 20 m²', () {
      expect(calculerSurface(4), closeTo(20.0, 0.001));
    });
  });
}
