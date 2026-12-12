
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/fire_detection.dart';

class FireMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final List<FireDetection> detections;

  const FireMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.detections,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(latitude, longitude),
        initialZoom: 8,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.climapp',
        ),
        MarkerLayer(
          markers: [
            for (final detection in detections)
              Marker(
                point: LatLng(
                  detection.latitude,
                  detection.longitude,
                ),
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.local_fire_department,
                  color: Colors.red,
                  size: 30,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
