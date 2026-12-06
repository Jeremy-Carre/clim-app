import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:climapp/providers/temperature_mode_provider.dart';
import 'package:climapp/models/temperature_mods.dart';

class TemperatureTrendCard extends StatelessWidget {
  final double variation;

  const TemperatureTrendCard({super.key, required this.variation});

  @override
  Widget build(BuildContext context) {
    final mod = context.watch<TemperatureModeProvider>().mod;

    final valeur = mod == TemperatureMods.fahrenheit
        ? variation * 9 / 5
        : variation;

    final unite = mod == TemperatureMods.fahrenheit ? '°F' : '°C';

    final couleur = variation > 0
        ? Colors.red
        : variation < 0
        ? Colors.blue
        : Colors.grey;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              variation > 0
                  ? Icons.trending_up
                  : variation < 0
                  ? Icons.trending_down
                  : Icons.trending_flat,
              color: couleur,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${valeur > 0 ? "+" : ""}${valeur.toStringAsFixed(1)} $unite',
                    style: TextStyle(
                      color: couleur,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Évolution moyenne'),
                  const Text('10 premières / 10 dernières années'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
