import '../models/ensoleillement_mensuel.dart';

const double rendementPanneau = 0.20;
const double ratioPerformance = 0.80;

const joursParMois = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
double calculerProductionMensuelle(
  EnsoleillementMensuel donnee,
  double surface,
) {
  return donnee.ensoleillement *
      joursParMois[donnee.mois - 1] *
      surface *
      rendementPanneau *
      ratioPerformance;
}

double calculerProductionAnnuelle(
  List<EnsoleillementMensuel> donnees,
  double surface,
) {
  return donnees.fold<double>(
    0,
    (total, d) => total + calculerProductionMensuelle(d, surface),
  );
}
double calculerPuissanceCrete(double surface) {
  return surface * rendementPanneau;
}

double calculerSurface(double puissanceCrete) {
  return puissanceCrete / rendementPanneau;
}
