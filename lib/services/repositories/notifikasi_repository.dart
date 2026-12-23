import 'package:saber/models/notifikasi.dart';

/// Akses data notifikasi dalam aplikasi.
abstract interface class NotifikasiRepository {
  /// Notifikasi dalam aplikasi milik pengguna, terbaru di awal.
  Future<List<Notifikasi>> daftarNotifikasi(String userId);

  /// Menandai semua notifikasi milik pengguna sebagai sudah dibaca.
  Future<void> tandaiNotifikasiDibaca(String userId);
}
