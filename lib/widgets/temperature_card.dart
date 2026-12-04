import 'package:climapp/models/temperature_annuelle.dart';
import 'package:climapp/models/temperature_mods.dart';
import 'package:climapp/widgets/thermometer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:climapp/providers/temperature_mode_provider.dart';

class TemperatureCard extends StatelessWidget {
  final TemperatureAnnuelle temperatureAnnuelle;
  const TemperatureCard({
    super.key,
    required this.temperatureAnnuelle,
  });
  @override
  Widget build(BuildContext context) {
    final temperatureMods = context.watch<TemperatureModeProvider>().mod;
    final valeur = temperatureMods == TemperatureMods.fahrenheit
        ? temperatureAnnuelle.temperature * 9 / 5 + 32
        : temperatureAnnuelle.temperature;
    final unite = temperatureMods == TemperatureMods.fahrenheit ? '°F' : '°C';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${temperatureAnnuelle.annee}'),
            Thermometer(temperature: temperatureAnnuelle.temperature),
            Text('${valeur.toStringAsFixed(1)} $unite'),
          ],
        ),
      ),
    );
  }
}
