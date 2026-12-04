import 'package:flutter/foundation.dart';

class LocationProvider with ChangeNotifier {
  double? _latitude;
  double? _longitude;
  String? _name;

  void setLocationValues({
    required double latitude,
    required double longitude,
    String? name,
  }) {
    _latitude = latitude;
    _longitude = longitude;
    _name = name;
    notifyListeners();
  }

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get name => _name;
}
