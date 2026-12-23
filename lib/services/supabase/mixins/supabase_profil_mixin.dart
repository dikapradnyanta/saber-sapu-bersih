import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Pembacaan profil pengguna.
mixin SupabaseProfilMixin on SupabaseSaberState {
  @override
  Future<List<Profile>> daftarProfil() async {
    final UserRole? role = pengguna?.role;
    if (role == UserRole.petugas || role == UserRole.admin) {
      // Petugas dan admin boleh membaca semua profil.
      final List<Map<String, dynamic>> baris =
          await client.from('profiles').select();
      return baris.map(_profilDariBaris).toList();
    }
    // Warga hanya boleh melihat papan peringkat (view, bukan daftar profil).
    final List<Map<String, dynamic>> baris =
        await client.from('papan_peringkat').select('id,nama,poin,poin_mingguan,poin_bulanan');
    return baris
        .map((Map<String, dynamic> b) => Profile(
              id: b['id'] as String,
              nama: (b['nama'] as String?) ?? '',
              role: UserRole.warga,
              poin: (b['poin'] as num?)?.toInt() ?? 0,
              poinMingguan: (b['poin_mingguan'] as num?)?.toInt() ?? 0,
              poinBulanan: (b['poin_bulanan'] as num?)?.toInt() ?? 0,
            ))
        .toList();
  }

  @override
  Future<Profile?> profil(String id) async {
    final Map<String, dynamic>? baris =
        await client.from('profiles').select().eq('id', id).maybeSingle();
    return baris == null ? null : _profilDariBaris(baris);
  }

  /// Ambil profil satu akun dari tabel `profiles`.
  @override
  Future<Profile> profilUser(String id) async {
    final Map<String, dynamic>? baris =
        await client.from('profiles').select().eq('id', id).maybeSingle();
    if (baris == null) {
      throw const AuthException('Profil akun tidak ditemukan');
    }
    return _profilDariBaris(baris);
  }

  Profile _profilDariBaris(Map<String, dynamic> baris) => Profile(
        id: baris['id'] as String,
        nama: (baris['nama'] as String?) ?? '',
        role: _peranDariTeks(baris['role'] as String?),
        poin: (baris['poin'] as num?)?.toInt() ?? 0,
      );

  static UserRole _peranDariTeks(String? teks) => switch (teks) {
        'petugas' => UserRole.petugas,
        'admin' => UserRole.admin,
        _ => UserRole.warga,
      };
}
