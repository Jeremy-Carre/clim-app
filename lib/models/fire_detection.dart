class FireDetection {
  final double latitude;
  final double longitude;
  final DateTime date;
  final double intensite;
  final String satellite;
  final String confiance;

  const FireDetection({
    required this.latitude,
    required this.longitude,
    required this.date,
    required this.intensite,
    required this.satellite,
    required this.confiance,
  });
}