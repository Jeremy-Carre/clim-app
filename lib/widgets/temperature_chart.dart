import 'package:climapp/calculs/temperature_calculs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:climapp/models/temperature_annuelle.dart';
import 'package:climapp/models/temperature_mods.dart';
import 'package:climapp/providers/temperature_mode_provider.dart';
import 'package:provider/provider.dart';

class TemperatureChart extends StatelessWidget {
  final List<TemperatureAnnuelle> temperatures;
  const TemperatureChart({super.key, required this.temperatures});

  @override
  Widget build(BuildContext context) {
    final mod = context.watch<TemperatureModeProvider>().mod;
    final points = temperatures.map((t) {
      final valeur = mod == TemperatureMods.fahrenheit
          ? t.temperature * 9 / 5 + 32
          : t.temperature;

      return FlSpot(t.annee.toDouble(), valeur);
    }).toList();
    if (points.isEmpty) {
      return const Center(child: Text('Aucune donnée'));
    }
    final a = calculerPente(temperatures);
    final b = calculerOrdonneeOrigine(temperatures);
    final penteDecennale = mod == TemperatureMods.fahrenheit
        ? a * 10 * 9 / 5
        : a * 10;

    final unite = mod == TemperatureMods.fahrenheit ? '°F' : '°C';
    final pointsDroite = temperatures.map((t) {
      final y = a * t.annee + b;
      final valeur = mod == TemperatureMods.fahrenheit ? y * 9 / 5 + 32 : y;
      return FlSpot(t.annee.toDouble(), valeur);
    }).toList();
    return Column(
      children: [
        if (temperatures.length >= 2)
          Text(
            'Tendance : ${penteDecennale.toStringAsFixed(2)} $unite/décennie',
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        Expanded(
          child: LineChart(
            LineChartData(
              titlesData: FlTitlesData(
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    minIncluded: false,
                    maxIncluded: false,
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 10,
                    reservedSize: 25,
                    minIncluded: true,
                    maxIncluded: true,
                    getTitlesWidget: (value, meta) {
                      return Text(value.toInt().toString());
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: points,
                  color: Colors.blue,
                  barWidth: 2,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  preventCurveOverShooting: true,
                  dotData: const FlDotData(show: false),
                ),
                if (temperatures.length >=
                    2) // min 2 poit pour determiner une pente
                  LineChartBarData(
                    spots: pointsDroite,
                    color: Colors.red,
                    barWidth: 2,
                    isCurved: false,
                    dotData: const FlDotData(show: false),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
