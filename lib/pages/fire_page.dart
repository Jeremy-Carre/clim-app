import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../calculs/fire_calculs.dart';
import '../models/fire_detection.dart';
import '../providers/location_provider.dart';
import '../services/firms_service.dart';
import '../widgets/fire_map.dart';

class FirePage extends StatefulWidget {
  final String title;

  const FirePage({
    super.key,
    required this.title,
  });

  @override
  State<FirePage> createState() => _FirePageState();
}

class _FirePageState extends State<FirePage> {
  final FirmsService _firmsService = FirmsService();

  DateTime _dateDebut =
      DateTime.now().subtract(const Duration(days: 6));
  DateTime _dateFin = DateTime.now();

  List<FireDetection> _detections = [];
  bool _chargement = false;
  String? _erreur;
  bool _rechercheEffectuee = false;

  Future<void> _choisirDate({required bool debut}) async {
    final dateChoisie = await showDatePicker(
      context: context,
      initialDate: debut ? _dateDebut : _dateFin,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (dateChoisie == null || !mounted) return;

    setState(() {
      if (debut) {
        _dateDebut = dateChoisie;
        if (_dateDebut.isAfter(_dateFin)) {
          _dateFin = _dateDebut;
        }
      } else {
        _dateFin = dateChoisie;
        if (_dateFin.isBefore(_dateDebut)) {
          _dateDebut = _dateFin;
        }
      }
    });
  }

  String _formaterDate(DateTime date) {
    final jour = date.day.toString().padLeft(2, '0');
    final mois = date.month.toString().padLeft(2, '0');
    return '$jour/$mois/${date.year}';
  }

  Future<void> _rechercherDetections() async {
    final location = context.read<LocationProvider>();
    final latitude = location.latitude;
    final longitude = location.longitude;

    if (latitude == null || longitude == null) {
      setState(() {
        _erreur = 'Choisissez un lieu.';
      });
      return;
    }

    setState(() {
      _chargement = true;
      _erreur = null;
      _rechercheEffectuee = false;
      _detections = [];
    });

    try {
      final zone = calculerZoneFirms(
        latitude: latitude,
        longitude: longitude,
        rayonKm: 50,
      );

      final resultats = await _firmsService.recupererDetections(
        dateDebut: _dateDebut,
        dateFin: _dateFin,
        zone: zone,
      );

      if (!mounted) return;

      setState(() {
        _detections = resultats;
        _rechercheEffectuee = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erreur = 'Impossible de récupérer les détections : $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  Widget _titreSection(String titre, IconData icone) {
    return Row(
      children: [
        Icon(icone, size: 22),
        const SizedBox(width: 8),
        Text(
          titre,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _carteStatistique({
    required String titre,
    required String valeur,
    required IconData icone,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 26),
            const SizedBox(height: 8),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(titre),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = context.watch<LocationProvider>();
    final latitude = location.latitude;
    final longitude = location.longitude;

    final jourActif = trouverJourPlusActif(_detections);
    final detectionIntense =
        trouverDetectionPlusIntense(_detections);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titreSection(
                      'Zone surveillée',
                      Icons.location_on,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      location.name ?? 'Aucun lieu sélectionné',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (latitude != null && longitude != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Latitude : ${latitude.toStringAsFixed(4)}',
                      ),
                      Text(
                        'Longitude : ${longitude.toStringAsFixed(4)}',
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text('Rayon de recherche : 50 km'),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titreSection(
                      'Période d’analyse',
                      Icons.calendar_month,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                _choisirDate(debut: true),
                            child: Text(
                              'Début\n${_formaterDate(_dateDebut)}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                _choisirDate(debut: false),
                            child: Text(
                              'Fin\n${_formaterDate(_dateFin)}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _chargement ||
                                latitude == null ||
                                longitude == null
                            ? null
                            : _rechercherDetections,
                        icon: const Icon(Icons.search),
                        label: const Text('Rechercher les détections'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_chargement)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Récupération des données NASA...'),
                  ],
                ),
              ),
            if (_erreur != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _erreur!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_rechercheEffectuee) ...[
              Row(
                children: [
                  Expanded(
                    child: _carteStatistique(
                      titre: 'Détections',
                      valeur: '${compterDetections(_detections)}',
                      icone: Icons.local_fire_department,
                    ),
                  ),
                  Expanded(
                    child: _carteStatistique(
                      titre: 'FRP maximale',
                      valeur: detectionIntense == null
                          ? '—'
                          : '${detectionIntense.intensite} MW',
                      icone: Icons.bolt,
                    ),
                  ),
                ],
              ),
              if (jourActif != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Jour le plus actif'),
                    subtitle: Text(_formaterDate(jourActif)),
                  ),
                ),
            ],
              SizedBox(
                height: 350,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: latitude == null || longitude == null
                      ? const Center(
                          child: Text(
                            'Sélectionnez un lieu pour afficher la carte.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : FireMap(
                          latitude: latitude,
                          longitude: longitude,
                          detections: _detections,
                        ),
                ),
              ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Text(
                  'Une détection satellite est un point chaud, '
                  'pas nécessairement un incendie distinct.',
                  style: TextStyle(fontSize: 11),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Source : NASA FIRMS — VIIRS NOAA-20',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}
