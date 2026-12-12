import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

class RentabiliteChart extends StatelessWidget {
  final double gainAnnuel;
  final double coutInstallation;

  const RentabiliteChart({
    super.key,
    required this.gainAnnuel,
    required this.coutInstallation,
  });

  @override
  Widget build(BuildContext context) {
    const double duree = 30;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: duree,
        minY: 0,

        lineBarsData: [
          // Gains cumulés
          LineChartBarData(
            spots: [const FlSpot(0, 0), FlSpot(duree, duree * gainAnnuel)],
            color: Colors.green,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),

          // Coût initial
          LineChartBarData(
            spots: [
              FlSpot(0, coutInstallation),
              FlSpot(duree, coutInstallation),
            ],
            color: Colors.red,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
        ],

        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),

          bottomTitles: AxisTitles(
            axisNameWidget: const Text('Années'),
            axisNameSize: 24,
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              getTitlesWidget: (value, meta) => Text('${value.toInt()}'),
            ),
          ),

          leftTitles: const AxisTitles(
            axisNameWidget: Text('€'),
            axisNameSize: 20,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              maxIncluded: false,
              minIncluded: false,
            ),
          ),
        ),
      ),
    );
  }
}
