import 'package:flutter_test/flutter_test.dart';

import 'package:climapp/calculs/rentabilite_calculs.dart';

void main() {
  test('Calcul des économies annuelles', () {
    expect(calculerEconomieAnnuelle(4000, 0.5, 0.2001), closeTo(400.20, 0.001));
  });

  test('Calcul du revenu de revente', () {
    expect(calculerRevenuRevente(4000, 0.5, 0.04), closeTo(80, 0.001));
  });

  test('Calcul du gain annuel', () {
    expect(calculerGainAnnuel(400.20, 80), closeTo(480.20, 0.001));
  });

  test('Calcul du temps amortissement', () {
    expect(calculerTempsAmortissement(7500, 480.20), closeTo(15.6185, 0.001));
  });

  test('Calcul du coût installation', () {
    expect(calculerCoutInstallation(3), 7500);
  });

  test('Amortissement impossible sans gain', () {
    expect(calculerTempsAmortissement(7500, 0), double.infinity);
  });

  test('Autoconsommation totale : aucune revente', () {
    expect(calculerRevenuRevente(4000, 1, 0.04), 0);
  });

  test('Autoconsommation nulle : aucune économie', () {
    expect(calculerEconomieAnnuelle(4000, 0, 0.2001), 0);
  });
}
