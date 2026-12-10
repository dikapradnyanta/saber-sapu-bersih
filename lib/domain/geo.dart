import 'dart:math';

/// Radius bumi dalam meter.
///
/// Nilainya harus sama dengan radius yang dipakai fungsi `haversine` di SQL,
/// supaya hasil Dart dan database tidak berbeda.
const double earthRadiusMeters = 6371000;

/// Jarak dua titik koordinat dalam meter, dihitung dengan rumus haversine.
double haversineDistanceMeters({
  required double lat1,
  required double lon1,
  required double lat2,
  required double lon2,
}) {
  const double degToRad = pi / 180;

  final double dLat = (lat2 - lat1) * degToRad;
  final double dLon = (lon2 - lon1) * degToRad;

  final double a =
      pow(sin(dLat / 2), 2) +
      cos(lat1 * degToRad) * cos(lat2 * degToRad) * pow(sin(dLon / 2), 2);

  // min(1) menjaga asin tetap dalam rentang [-1, 1] untuk pembulatan floating point.
  return 2 * earthRadiusMeters * asin(sqrt(min(1.0, a)));
}
