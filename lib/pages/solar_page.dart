import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/notification_type.dart';
import '../widgets/notification_dialog.dart';
import '../providers/location_provider.dart';
import '../services/nasa_service.dart';

import '../widgets/solar_chart.dart';
import '../widgets/solar_production_card.dart';
import '../providers/solar_provider.dart';

class SolarPage extends StatefulWidget {
  final String title;

  const SolarPage({super.key, required this.title});

  @override
  State<SolarPage> createState() => _SolarPageState();
}

class _SolarPageState extends State<SolarPage> {
  final _surfaceController = TextEditingController(text: '15');
  final _puissanceController = TextEditingController(text: '3');
  late final LocationProvider _locationProvider;
  final NasaService nasaService = NasaService();

  bool isLoading = false;
  String? erreur;

  void modifierSurface(String texte) {
    final valeur = double.tryParse(texte.replaceAll(',', '.'));

    if (valeur == null || !valeur.isFinite || valeur <= 0) return; // isFinite vérifie si la valeur est un nombre fini (pas infini ou NaN)
    final solaire = context.read<SolarProvider>();
    
      solaire.setSurface(valeur);
      _puissanceController.text = solaire.puissanceCrete.toStringAsFixed(2);
    
  }

  void modifierPuissance(String texte) {
    final valeur = double.tryParse(texte.replaceAll(',', '.'));

    if (valeur == null || !valeur.isFinite || valeur <= 0) return;
    final solaire = context.read<SolarProvider>();

  
      solaire.setPuissanceCrete(valeur);
      _surfaceController.text = solaire.surface.toStringAsFixed(2);
  
  }

  Future<void> rechercher() async {
    final latitude = _locationProvider.latitude;
    final longitude = _locationProvider.longitude;

    if (latitude == null || longitude == null) return;

    setState(() {
      isLoading = true;
      erreur = null;
    });
    context.read<SolarProvider>().setEnsoleillements([]);

    try {
      final resultat = await nasaService.recupererEnsoleillement(
        latitude: latitude,
        longitude: longitude,
      );

      if (!mounted) return;

      context.read<SolarProvider>().setEnsoleillements(
        resultat.ensoleillements,
      );
      if (resultat.depuisCache) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Données récupérées depuis le cache'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      //throw Exception('Erreur simulée pour le test'); juste pour le test de l'affichage de l'erreur
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = 'Impossible de récupérer les données solaires.';
      });

      showDialog(
        context: context,
        builder: (context) =>
            NotificationDialog(message: erreur!, type: NotificationType.error),
      );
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

    _locationProvider = context.read<LocationProvider>();
    _locationProvider.addListener(rechercher);
  }

  @override
  void dispose() {
    _locationProvider.removeListener(rechercher);
    _surfaceController.dispose();
    _puissanceController.dispose();
    super.dispose();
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
            'Source : NASA POWER',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget afficherResultats() {
    final solaire = context.watch<SolarProvider>();
    final surface = solaire.surface;
    final ensoleillements = solaire.ensoleillements;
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
              onPressed: rechercher,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (ensoleillements.isEmpty) {
      return const Center(child: Text('Sélectionnez un lieu sur la carte'));
    }

    return Center(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _surfaceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Surface',
                    suffixText: 'm²',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: modifierSurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _puissanceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Puissance',
                    suffixText: 'kWc',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: modifierPuissance,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SolarProductionCard(
            production: solaire.productionAnnuelle,
          ),
          const SizedBox(height: 12),
          const Text(
            'Rendement : 20 % | PR : 80 % | Panneaux horizontaux',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SolarChart(
              ensoleillements: ensoleillements,
              surface: surface,
            ),
          ),
        ],
      ),
    );
  }
}
