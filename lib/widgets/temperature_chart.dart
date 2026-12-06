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
    return LineChart(
      LineChartData(
        titlesData: FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 10,
              reservedSize: 25,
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
        ],
      ),
    );
  }
}
