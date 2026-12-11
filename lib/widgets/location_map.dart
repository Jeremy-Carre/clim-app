import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../providers/location_provider.dart';
import '../services/geocoding_service.dart';
import '../models/lieu_favori.dart';
import '../providers/favoris_provider.dart';

class LocationMap extends StatefulWidget {
  const LocationMap({super.key});
  @override
  State<LocationMap> createState() => _LocationMapState();
}

class _LocationMapState extends State<LocationMap> {
  final GeocodingService geocodingService = GeocodingService();
  final TextEditingController _cityController = TextEditingController();
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(48.8566, 2.3522); // paris
  @override
  void initState() {
    super.initState();

    context.read<LocationProvider>().addListener(_mettreAJourCarte);
  }
    // Recentrer la carte lorsque le lieu change.
  void _mettreAJourCarte() {
    final location = context.read<LocationProvider>();

    if (location.latitude == null || location.longitude == null) {
      return;
    }

    final nouveauCentre = LatLng(
      location.latitude!,
      location.longitude!,
    );

    setState(() {
      _center = nouveauCentre;
    });

    _mapController.move(nouveauCentre, 12.0);
  }

    // Ajouter le lieu sélectionné aux favoris.
  Future<void> _ajouterAuxFavoris() async {
    final location = context.read<LocationProvider>();

    if (location.latitude == null || location.longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un lieu.'),
        ),
      );
      return;
    }

    final nom = location.name?.trim();

    final lieu = LieuFavori(
      nom: nom == null || nom.isEmpty ? 'Lieu sans nom' : nom,
      latitude: location.latitude!,
      longitude: location.longitude!,
    );

    try {
      await context.read<FavorisProvider>().ajouterFavori(lieu);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lieu ajouté aux favoris !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la sauvegarde du favori.'),
        ),
      );
    }
  }

  // Rechercher une ville et centrer la carte
  Future<void> _searchCity() async {
    try {
      if (_cityController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez entrer un nom de ville valide.'),
          ),
        );
        return;
      }

      Map<String, double> location = await geocodingService.trouverCoordonnees(
        _cityController.text,
      );
      if (!mounted) return; // Vérifier que le widget est toujours monté après la requête HTTP.
      if (location.isNotEmpty) {
        context.read<LocationProvider>().setLocationValues(
          latitude: location['latitude']!,
          longitude: location['longitude']!,
          name: _cityController.text.trim(),
        );
        setState(() {
          _center = LatLng(location['latitude']!, location['longitude']!);
        });
        _mapController.move(_center, 12.0); // Centrer la carte
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aucune position trouvée pour cette ville.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du géocodage : ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la ville',
                    border: OutlineInputBorder(),
                    icon: Icon(Icons.location_city),
                  ),
                  onSubmitted: (_) => _searchCity(),
                ),
              ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  heroTag: 'bouton_recherche', //heroTag pour éviter conflits entre floatingbuttons
                  onPressed: _searchCity,
                  child: const Icon(Icons.search),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  heroTag: 'bouton_favori',     //Bouton favori pas très beau, on peut changer sinon
                  onPressed: _ajouterAuxFavoris,
                  tooltip: 'Ajouter aux favoris',
                  child: const Icon(Icons.favorite),
                ),
            ],
          ),
        ),
        Expanded(
          child: FlutterMap(
            mapController: _mapController, // Ajout du contrôleur
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 12.0,
              onLongPress: (_, point) async {
                String? nomLieu;
                try {
                  nomLieu = await geocodingService.trouverNomLieu(
                    point.latitude,
                    point.longitude,
                  );
                } catch (e) {
                  // le lieu est tout de meme sélection sans nom .
                }
                if (!context.mounted) return;
                setState(() {
                  _center = point;
                  _cityController.text = nomLieu ?? 'Lieu sans nom';
                });

                context.read<LocationProvider>().setLocationValues(
                  latitude: point.latitude,
                  longitude: point.longitude,
                  name: nomLieu,
                );
              },
            ),

            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'fr.climapp',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
              SimpleAttributionLayer(
                builder: (context) =>
                    const Text('© OpenStreetMap contributors'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    context.read<LocationProvider>().removeListener(_mettreAJourCarte);

    _cityController.dispose();
    _mapController.dispose();

    super.dispose();
  }
}
