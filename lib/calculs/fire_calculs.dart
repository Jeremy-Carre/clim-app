
import 'dart:math' as math;

import '../models/fire_detection.dart';

/// Construit un rectangle géographique autour d'un point.
/// Le rayon correspond approximativement à la distance entre
/// le centre et chaque côté du rectangle.
/// Format NASA FIRMS : ouest,sud,est,nord.
String calculerZoneFirms({
  required double latitude,
  required double longitude,
  required double rayonKm,
}) {
  if (!latitude.isFinite ||
      latitude < -90 ||
      latitude > 90) {
    throw ArgumentError('Latitude invalide.');
  }

  if (!longitude.isFinite ||
      longitude < -180 ||
      longitude > 180) {
    throw ArgumentError('Longitude invalide.');
  }

  if (rayonKm <= 0 || !rayonKm.isFinite) {
    throw ArgumentError('Le rayon doit être positif et fini.');
  }

  final deltaLatitude = rayonKm / 111.32;

  final cosLatitude =
      math.cos(latitude * math.pi / 180).abs();

  if (cosLatitude < 0.000001) {
    throw ArgumentError(
      'Le calcul du rectangle est imprécis près des pôles.',
    );
  }

  final deltaLongitude = rayonKm / (111.32 * cosLatitude);

  final sud = (latitude - deltaLatitude).clamp(-90.0, 90.0);
  final nord = (latitude + deltaLatitude).clamp(-90.0, 90.0);
  final ouest =
      (longitude - deltaLongitude).clamp(-180.0, 180.0);
  final est =
      (longitude + deltaLongitude).clamp(-180.0, 180.0);

  return '${ouest.toStringAsFixed(5)},'
      '${sud.toStringAsFixed(5)},'
      '${est.toStringAsFixed(5)},'
      '${nord.toStringAsFixed(5)}';
}

/// Retourne le nombre total de détections satellites.
int compterDetections(List<FireDetection> detections) {
  return detections.length;
}

/// Retourne le jour qui contient le plus de détections.
/// Retourne null si la liste est vide.
DateTime? trouverJourPlusActif(
  List<FireDetection> detections,
) {
  if (detections.isEmpty) return null;

  final compteParJour = <DateTime, int>{};

  for (final detection in detections) {
    final jour = DateTime(
      detection.date.year,
      detection.date.month,
      detection.date.day,
    );

    compteParJour[jour] = (compteParJour[jour] ?? 0) + 1;
  }

  DateTime? jourPlusActif;
  var maximum = 0;

  compteParJour.forEach((jour, nombre) {
    if (nombre > maximum) {
      maximum = nombre;
      jourPlusActif = jour;
    }
  });

  return jourPlusActif;
}

/// Retourne la détection dont la puissance radiative (FRP)
/// est la plus élevée.
/// Retourne null si la liste est vide.
FireDetection? trouverDetectionPlusIntense(
  List<FireDetection> detections,
) {
  if (detections.isEmpty) return null;

  var plusIntense = detections.first;

  for (final detection in detections.skip(1)) {
    if (detection.intensite > plusIntense.intensite) {
      plusIntense = detection;
    }
  }

  return plusIntense;
}
