import 'package:material_ui/material_ui.dart';

class SolarProductionCard extends StatelessWidget {
  final double production;

  const SolarProductionCard({super.key, required this.production});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.wb_sunny, color: Colors.orange, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: production),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Text(
                        '${value.toStringAsFixed(2)} kWh/an',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  const Text('Production annuelle estimée'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
