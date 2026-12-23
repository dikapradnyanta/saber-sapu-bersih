import 'package:saber/models/profil.dart';

/// Akses data untuk sesi masuk dan akun pengguna.
abstract interface class AuthRepository {
  /// Profil akun yang sedang masuk, null kalau belum ada sesi.
  Profile? get penggunaSaatIni;

  /// Masuk dengan email dan kata sandi.
  ///
  /// Lempar [AuthException] kalau email atau kata sandi salah.
  Future<Profile> masuk({required String email, required String sandi});

  /// Membuat akun baru. Peran awal selalu warga.
  Future<Profile> daftarAkun({
    required String nama,
    required String email,
    required String sandi,
  });

  /// Mengakhiri sesi.
  Future<void> keluar();
}
