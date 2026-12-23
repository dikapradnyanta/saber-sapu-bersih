import 'package:saber/models/kode_undangan.dart';

/// Akses data kode undangan petugas.
abstract interface class KodeUndanganRepository {
  /// Memakai kode undangan petugas.
  ///
  /// True kalau kode ada, belum dipakai, dan belum kedaluwarsa. Kode yang
  /// dipakai tidak bisa dipakai akun lain.
  Future<bool> pakaiKodeUndangan({required String kode, required String userId});

  /// Semua kode undangan. Hanya admin yang boleh memanggilnya.
  Future<List<InviteCode>> daftarKodeUndangan();

  /// Membuat kode undangan dan mengembalikan kodenya.
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  });

  /// Mengubah status kode undangan (dicabut atau diarsipkan).
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  });

  /// Menghapus kode undangan.
  Future<void> hapusKodeUndangan(String kode);
}
