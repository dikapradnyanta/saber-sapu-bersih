import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/geo.dart';

void main() {
  group('haversineDistanceMeters', () {
    test('titik yang sama berjarak 0 meter', () {
      expect(
        haversineDistanceMeters(lat1: -8.65, lon1: 115.22, lat2: -8.65, lon2: 115.22),
        0,
      );
    });

    test('satu derajat lintang sekitar 111195 meter', () {
      final double jarak = haversineDistanceMeters(
        lat1: 0,
        lon1: 0,
        lat2: 1,
        lon2: 0,
      );

      expect(jarak, closeTo(111194.9, 1));
    });

    test('jarak dihitung simetris', () {
      final double a = haversineDistanceMeters(lat1: -8.65, lon1: 115.22, lat2: -8.66, lon2: 115.23);
      final double b = haversineDistanceMeters(lat1: -8.66, lon1: 115.23, lat2: -8.65, lon2: 115.22);

      expect(a, closeTo(b, 0.000001));
    });
  });
}
