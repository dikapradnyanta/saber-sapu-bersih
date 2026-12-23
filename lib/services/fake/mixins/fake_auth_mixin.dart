import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Operasi sesi masuk dan akun, versi in-memory.
mixin FakeAuthMixin on FakeSaberState {
  @override
  Profile? get penggunaSaatIni => pengguna;

  @override
  Future<Profile> masuk({required String email, required String sandi}) async {
    if (email.trim().isEmpty || sandi.isEmpty) {
      throw const AuthException('Email dan kata sandi wajib diisi');
    }
    // Peran ditentukan dari-awalan email supaya mode demo bisa mencoba
    // semua peran tanpa server: petugas@..., admin@..., selain itu warga.
    final String nama = email.split('@').first;
    final UserRole role = email.startsWith('admin')
        ? UserRole.admin
        : email.startsWith('petugas')
            ? UserRole.petugas
            : UserRole.warga;
    pengguna = Profile(id: '$nama-1', nama: nama, role: role);
    return pengguna!;
  }

  @override
  Future<Profile> daftarAkun({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    if (nama.trim().isEmpty || email.trim().isEmpty || sandi.isEmpty) {
      throw const AuthException('Nama, email, dan kata sandi wajib diisi');
    }
    pengguna = Profile(id: idBaru('warga'), nama: nama.trim(), role: UserRole.warga);
    return pengguna!;
  }

  @override
  Future<void> keluar() async {
    pengguna = null;
  }
}
