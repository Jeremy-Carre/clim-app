const double coutParKwc = 2500.0;
const double tarifReventeReference = 0.04;
const double tauxAutoconsommationDefaut = 0.5;
double calculerEconomieAnnuelle(
  double production,
  double tauxAutoconsommation,
  double prixElectricite,
) => production * tauxAutoconsommation * prixElectricite;

double calculerRevenuRevente(
  double production,
  double tauxAutoconsommation,
  double prixRevente,
) => production * (1 - tauxAutoconsommation) * prixRevente;

double calculerGainAnnuel(double economie, double revenuRevente) =>
    economie + revenuRevente;

double calculerTempsAmortissement(double coutInstallation, double gainAnnuel) =>
    gainAnnuel <= 0 ? double.infinity : coutInstallation / gainAnnuel;

double calculerCoutInstallation(double puissanceCrete) =>
    puissanceCrete * coutParKwc;
