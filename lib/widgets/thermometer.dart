import 'package:material_ui/material_ui.dart';

class Thermometer extends StatelessWidget {
  final double temperature;

  const Thermometer({super.key, required this.temperature});

  String getTemperatureImage() {
    if (temperature < 10) {
      return 'assets/images/thermometer_blue.png';
    }

    if (temperature < 20) {
      return 'assets/images/thermometer_medium.png';
    }

    return 'assets/images/thermometer_red.png';
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(getTemperatureImage(), height: 45);
  }
}
