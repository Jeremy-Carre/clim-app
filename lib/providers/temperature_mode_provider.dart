import 'package:climapp/models/temperature_mods.dart';
import 'package:material_ui/material_ui.dart';

class TemperatureModeProvider with ChangeNotifier {
  TemperatureMods _mode = TemperatureMods.celsius;
  TemperatureMods get mod => _mode;
  void setMode(TemperatureMods mode) {
    _mode = mode;
    notifyListeners();
  }
}
