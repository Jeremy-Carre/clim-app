import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/ensoleillement_mensuel.dart';
import '../calculs/solaire_calculs.dart';

class SolarChart extends StatelessWidget {
  static const mois = [
    'Jan',
    'Fév',
    'Mar',
    'Avr',
    'Mai',
    'Juin',
    'Juil',
    'Août',
    'Sep',
    'Oct',
    'Nov',
    'Déc',
  ];
  final List<EnsoleillementMensuel> ensoleillements;
  final double surface;

  const SolarChart({
    super.key,
    required this.ensoleillements,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) {
    final barres = ensoleillements.map((d) {
      return BarChartGroupData(
        x: d.mois,
        barRods: [
          BarChartRodData(
            toY: calculerProductionMensuelle(d, surface),
            color: Colors.green,
            width: 12,
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        barGroups: barres,
        minY: 0,
        titlesData: FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            axisNameWidget: const Text('kWh'),
            axisNameSize: 20,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              maxIncluded: false,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 25,
              getTitlesWidget: (value, meta) {
                return Text(
                  mois[value.toInt() - 1],
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
