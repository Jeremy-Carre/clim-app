import 'package:material_ui/material_ui.dart';
import 'package:climapp/widgets/thermometer.dart';

class FirePage extends StatelessWidget {
  final String title;
  const FirePage({super.key, required this.title});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Thermometer(temperature: -40),
              Thermometer(temperature: 15),
              Thermometer(temperature: 52),
            ],
          ),
        ],
      ),
    );
  }
}
