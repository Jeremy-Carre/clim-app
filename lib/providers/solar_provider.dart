import 'package:material_ui/material_ui.dart';

import '../calculs/solaire_calculs.dart';
import '../models/ensoleillement_mensuel.dart';

class SolarProvider extends ChangeNotifier {
  double _surface = 15.0;

  double get surface => _surface;
  List<EnsoleillementMensuel> _ensoleillements = [];

  List<EnsoleillementMensuel> get ensoleillements => _ensoleillements;

  double get puissanceCrete => calculerPuissanceCrete(_surface);

  void setSurface(double surface) {
    _surface = surface;
    notifyListeners();
  }

  void setPuissanceCrete(double puissance) {
    _surface = calculerSurface(puissance);
    notifyListeners();
  }

  double get productionAnnuelle =>
      calculerProductionAnnuelle(_ensoleillements, _surface);

  void setEnsoleillements(List<EnsoleillementMensuel> donnees) {
    _ensoleillements = donnees;
    notifyListeners();
  }
}
