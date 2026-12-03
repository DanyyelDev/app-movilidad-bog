import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

const double _earthRadiusM = 6371000;

/// Distancia en metros (fórmula del haversine).
double distanceMeters(LatLng a, LatLng b) {
  final dLat = _rad(b.latitude - a.latitude);
  final dLon = _rad(b.longitude - a.longitude);
  final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(a.latitude)) *
          math.cos(_rad(b.latitude)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return 2 * _earthRadiusM * math.asin(math.min(1, math.sqrt(h)));
}

double distanceKm(LatLng a, LatLng b) => distanceMeters(a, b) / 1000;

double pathLengthMeters(List<LatLng> pts) {
  var total = 0.0;
  for (var i = 1; i < pts.length; i++) {
    total += distanceMeters(pts[i - 1], pts[i]);
  }
  return total;
}

double _rad(double deg) => deg * math.pi / 180;

LatLng lerp(LatLng a, LatLng b, double t) => LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );

/// Trazado aproximado entre dos puntos: una curva suave que se desvía
/// [bend] (fracción de la distancia) para que las alternativas no se
/// superpongan en el mapa. NO es una ruta real por calles.
List<LatLng> approximatePath(LatLng a, LatLng b, {double bend = 0.08, int steps = 16}) {
  final dLat = b.latitude - a.latitude;
  final dLon = b.longitude - a.longitude;
  // Vector perpendicular.
  final pLat = -dLon;
  final pLon = dLat;
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final t = i / steps;
        final offset = math.sin(t * math.pi) * bend;
        return LatLng(
          a.latitude + dLat * t + pLat * offset,
          a.longitude + dLon * t + pLon * offset,
        );
      }(),
  ];
}

/// Recorta [meters] al inicio y al final del trazado (zonas de privacidad),
/// para que no se pueda inferir dónde vive o trabaja una persona.
/// Devuelve una lista vacía si el trazado es demasiado corto.
List<LatLng> trimPath(List<LatLng> pts, double meters) {
  if (pts.length < 2) return const [];
  if (pathLengthMeters(pts) <= meters * 2 + 50) return const [];
  final front = _trimFront(pts, meters);
  final back = _trimFront(front.reversed.toList(), meters);
  return back.reversed.toList();
}

List<LatLng> _trimFront(List<LatLng> pts, double meters) {
  var remaining = meters;
  for (var i = 1; i < pts.length; i++) {
    final seg = distanceMeters(pts[i - 1], pts[i]);
    if (seg >= remaining) {
      final start = lerp(pts[i - 1], pts[i], seg == 0 ? 0 : remaining / seg);
      return [start, ...pts.sublist(i)];
    }
    remaining -= seg;
  }
  return const [];
}

/// Centro y zoom aproximados para encuadrar un conjunto de puntos.
({LatLng center, double zoom}) frame(List<LatLng> pts) {
  if (pts.isEmpty) return (center: LatLng(4.65, -74.09), zoom: 11);
  var minLat = pts.first.latitude, maxLat = pts.first.latitude;
  var minLon = pts.first.longitude, maxLon = pts.first.longitude;
  for (final p in pts) {
    minLat = math.min(minLat, p.latitude);
    maxLat = math.max(maxLat, p.latitude);
    minLon = math.min(minLon, p.longitude);
    maxLon = math.max(maxLon, p.longitude);
  }
  final span = math.max(maxLat - minLat, maxLon - minLon);
  final zoom = span > 0.2
      ? 10.5
      : span > 0.1
          ? 11.5
          : span > 0.05
              ? 12.5
              : span > 0.02
                  ? 13.5
                  : 14.5;
  return (
    center: LatLng((minLat + maxLat) / 2, (minLon + maxLon) / 2),
    zoom: zoom,
  );
}

/// Simplifica un trazado conservando uno de cada [step] puntos y los extremos.
List<LatLng> simplifyPath(List<LatLng> pts, {int step = 2}) {
  if (pts.length <= 3) return pts;
  return [
    for (var i = 0; i < pts.length; i++)
      if (i == 0 || i == pts.length - 1 || i % step == 0) pts[i],
  ];
}

/// Máscara de privacidad (guía 7.5): recorta [meters] al inicio y al final y
/// simplifica. Si el recorrido mide menos de [minKm], no se publica el
/// trazado (lista vacía: solo resumen).
List<LatLng> maskPath(List<LatLng> pts, double meters, double minKm) {
  if (pathLengthMeters(pts) < minKm * 1000) return const [];
  return simplifyPath(trimPath(pts, meters));
}
