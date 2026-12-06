import 'package:material_ui/material_ui.dart';
import 'package:climapp/models/temperature_annuelle.dart';
import 'package:climapp/services/nasa_service.dart';
import 'package:climapp/calculs/temperature_calculs.dart';
import 'package:provider/provider.dart';
import 'package:climapp/providers/location_provider.dart';
import 'package:climapp/widgets/temperature_chart.dart';
import 'package:climapp/widgets/temperature_trend_card.dart';

import '../widgets/temperature_card.dart';

// Attention affichage moche désolé c'est juste pour tester !!!

class TemperaturePage extends StatefulWidget {
  final String title;
  const TemperaturePage({super.key, required this.title});

  @override
  State<TemperaturePage> createState() => _TemperaturePageState();
}

class _TemperaturePageState extends State<TemperaturePage> {
  bool afficherGraphique = false;
  late final LocationProvider _locationProvider;
  final NasaService nasaService = NasaService();
  List<TemperatureAnnuelle> temperatures = [];
  Future<void> rechercher() async {
    setState(() {
      temperatures = [];
    });
    final latitude = _locationProvider.latitude;
    final longitude = _locationProvider.longitude;

    if (latitude == null || longitude == null) return;

    final resultats = await nasaService.recupererTemperatures(
      latitude: latitude,
      longitude: longitude,
    );

    if (!mounted) return;

    setState(() {
      temperatures = resultats;
    });
  }

  @override
  void initState() {
    super.initState();
    _locationProvider = context.read<LocationProvider>();
    _locationProvider.addListener(rechercher);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  afficherGraphique ? Icons.grid_view : Icons.show_chart,
                ),
                onPressed: () {
                  setState(() {
                    afficherGraphique = !afficherGraphique;
                  });
                },
              ),
            ],
          ),
          if (temperatures.length >= 20) ...[
            TemperatureTrendCard(
              variation: calculerRechauffement(temperatures),
            ),
            const SizedBox(height: 16),
          ],

          Expanded(
            child: afficherGraphique
                ? TemperatureChart(temperatures: temperatures)
                : GridView.extent(
                    maxCrossAxisExtent: 120,
                    mainAxisExtent: 110,
                    children: temperatures.map((t) {
                      return TemperatureCard(temperatureAnnuelle: t);
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _locationProvider.removeListener(rechercher);
    super.dispose();
  }
}
