import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'lokasi_models.dart';

/// Baca posisi GPS device.
///
/// Terpisah dari pencarian alamat supaya dua concerns yang berbeda tidak
/// bercampur di satu file.
class GpsService {
  const GpsService();

  /// Membaca posisi GPS device.
  ///
  /// Minta izin lokasi lebih dulu kalau belum diberikan.
  Future<({LatLng? titik, GagalLokasi? gagal})> posisiSaya() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (titik: null, gagal: GagalLokasi.layananMati);
      }

      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        return (titik: null, gagal: GagalLokasi.izin);
      }

      final Position posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return (titik: LatLng(posisi.latitude, posisi.longitude), gagal: null);
    } catch (_) {
      return (titik: null, gagal: GagalLokasi.gagal);
    }
  }
}
