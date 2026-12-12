import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/solar_provider.dart';
import '../services/cre_service.dart';
import '../calculs/rentabilite_calculs.dart';
import '../widgets/rentabilite_card.dart';
import '../widgets/rentabilite_chart.dart';

class RentabilitePage extends StatefulWidget {
  final String title;

  const RentabilitePage({super.key, required this.title});

  @override
  State<RentabilitePage> createState() => _RentabilitePageState();
}

class _RentabilitePageState extends State<RentabilitePage> {
  final CreService creService = CreService();

  double? prixElectricite;
  double prixRevente = tarifReventeReference;
  double tauxAutoconsommation = tauxAutoconsommationDefaut;
  double? coutInstallationPersonnalise;

  bool isLoading = false;
  String? erreur;

  final _prixElectriciteController = TextEditingController();

  final _prixReventeController = TextEditingController(
    text: tarifReventeReference.toString(),
  );

  final _coutInstallationController = TextEditingController();

  Future<void> recupererTarif() async {
    setState(() {
      isLoading = true;
      erreur = null;
    });

    try {
      final tarif = await creService.recupererTarifElectricite();

      if (!mounted) return;

      setState(() {
        prixElectricite = tarif;
        _prixElectriciteController.text = tarif.toString();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = 'Impossible de récupérer le tarif électrique.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    recupererTarif();
  }

  @override
  void dispose() {
    _prixElectriciteController.dispose();
    _prixReventeController.dispose();
    _coutInstallationController.dispose();
    creService.client.close();
    super.dispose();
  }

  Widget champNumerique({
    required TextEditingController controller,
    required String label,
    required String unite,
    required ValueChanged<String> onChanged,
    String? hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unite,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(child: afficherResultats()),
          const Text(
            'Sources : NASA POWER et CRE',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget afficherResultats() {
    final solaire = context.watch<SolarProvider>();

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (erreur != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(erreur!),
            ElevatedButton(
              onPressed: recupererTarif,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (solaire.ensoleillements.isEmpty) {
      return const Center(child: Text('Sélectionnez un lieu sur la carte'));
    }

    if (prixElectricite == null) {
      return const Center(child: Text('Tarif indisponible'));
    }

    // Calcul des résultats

    final production = solaire.productionAnnuelle;

    final coutInstallation =
        coutInstallationPersonnalise ??
        calculerCoutInstallation(solaire.puissanceCrete);

    final economie = calculerEconomieAnnuelle(
      production,
      tauxAutoconsommation,
      prixElectricite!,
    );

    final revenuRevente = calculerRevenuRevente(
      production,
      tauxAutoconsommation,
      prixRevente,
    );

    final gainAnnuel = calculerGainAnnuel(economie, revenuRevente);

    final amortissement = calculerTempsAmortissement(
      coutInstallation,
      gainAnnuel,
    );

    return ListView(
      children: [
        // Caractéristiques de l'installation

        Row(
          children: [
            Expanded(
              child: RentabiliteCard(
                titre: 'Puissance',
                valeur: solaire.puissanceCrete,
                unite: 'kWc',
                icone: Icons.solar_power,
                couleur: Colors.orange,
              ),
            ),
            Expanded(
              child: RentabiliteCard(
                titre: 'Production annuelle',
                valeur: production,
                unite: 'kWh/an',
                icone: Icons.bolt,
                couleur: Colors.amber,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Paramètres économiques
        champNumerique(
          controller: _prixElectriciteController,
          label: 'Prix électricité',
          unite: '€/kWh',
          onChanged: (texte) {
            final valeur = double.tryParse(texte.replaceAll(',', '.'));

            if (valeur == null || !valeur.isFinite || valeur < 0) {
              return;
            }

            setState(() {
              prixElectricite = valeur;
            });
          },
        ),

        const SizedBox(height: 12),

        champNumerique(
          controller: _prixReventeController,
          label: 'Tarif de revente',
          unite: '€/kWh',
          onChanged: (texte) {
            final valeur = double.tryParse(texte.replaceAll(',', '.'));

            if (valeur == null || !valeur.isFinite || valeur < 0) {
              return;
            }

            setState(() {
              prixRevente = valeur;
            });
          },
        ),

        const SizedBox(height: 12),

        champNumerique(
          controller: _coutInstallationController,
          label: "Coût de l'installation",
          unite: '€',
          hint: coutInstallation.toStringAsFixed(2),
          onChanged: (texte) {
            if (texte.trim().isEmpty) {
              setState(() {
                coutInstallationPersonnalise = null;
              });
              return;
            }

            final valeur = double.tryParse(texte.replaceAll(',', '.'));

            if (valeur == null || !valeur.isFinite || valeur <= 0) {
              return;
            }

            setState(() {
              coutInstallationPersonnalise = valeur;
            });
          },
        ),

        const SizedBox(height: 12),

        const Text(
          'Évolution des gains cumulés',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),

        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Gains cumulés', style: TextStyle(color: Colors.green)),
            SizedBox(width: 16),
            Text('Coût initial', style: TextStyle(color: Colors.red)),
          ],
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 250,
          child: RentabiliteChart(
            gainAnnuel: gainAnnuel,
            coutInstallation: coutInstallation,
          ),
        ),

        const SizedBox(height: 12),

        // Taux d'autoconsommation
        Text(
          'Autoconsommation : '
          '${(tauxAutoconsommation * 100).round()} %',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        Slider(
          value: tauxAutoconsommation,
          min: 0,
          max: 1,
          divisions: 100,
          label: '${(tauxAutoconsommation * 100).round()} %',
          onChanged: (valeur) {
            setState(() {
              tauxAutoconsommation = valeur;
            });
          },
        ),

        const Divider(),

        // Résultats économiques
        Row(
          children: [
            Expanded(
              child: RentabiliteCard(
                titre: 'Coût installation',
                valeur: coutInstallation,
                unite: '€',
                icone: Icons.construction,
                couleur: Colors.blueGrey,
              ),
            ),
            Expanded(
              child: RentabiliteCard(
                titre: 'Économies',
                valeur: economie,
                unite: '€/an',
                icone: Icons.savings,
                couleur: Colors.green,
              ),
            ),
          ],
        ),

        Row(
          children: [
            Expanded(
              child: RentabiliteCard(
                titre: 'Revente du surplus',
                valeur: revenuRevente,
                unite: '€/an',
                icone: Icons.sell,
                couleur: Colors.blue,
              ),
            ),
            Expanded(
              child: RentabiliteCard(
                titre: 'Gain annuel',
                valeur: gainAnnuel,
                unite: '€/an',
                icone: Icons.trending_up,
                couleur: Colors.green,
              ),
            ),
          ],
        ),

        RentabiliteCard(
          titre: "Temps d'amortissement",
          valeur: amortissement,
          unite: 'ans',
          icone: Icons.schedule,
          couleur: Colors.orange,
        ),

        const SizedBox(height: 12),

        // Informations sur les hypothèses
        const Text(
          'Tarifs français par défaut, '
          'modifiables selon votre situation.',
          style: TextStyle(fontSize: 11),
          textAlign: TextAlign.center,
        ),

        const Text(
          'Tarif de revente indicatif. '
          'Production et tarifs supposés constants.',
          style: TextStyle(fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
