/// Peran pengguna SaBer.
enum UserRole { warga, petugas, admin }

/// Label peran yang tampil di layar.
const Map<UserRole, String> userRoleLabels = {
  UserRole.warga: 'Warga',
  UserRole.petugas: 'Petugas',
  UserRole.admin: 'Admin',
};

/// Baca peran dari teks hasil penyimpanan atau database.
///
/// Teks yang tidak dikenal dianggap warga.
UserRole userRoleDariTeks(Object? teks) => switch (teks) {
      'petugas' => UserRole.petugas,
      'admin' => UserRole.admin,
      _ => UserRole.warga,
    };

/// Profil pengguna. `id` sama dengan id akun Supabase.
class Profile {
  const Profile({
    required this.id,
    required this.nama,
    required this.role,
    this.poin = 0,
    this.poinMingguan = 0,
    this.poinBulanan = 0,
  });

  final String id;
  final String nama;
  final UserRole role;
  final int poin;

  /// Poin dari laporan yang selesai dalam 7 hari terakhir.
  final int poinMingguan;

  /// Poin dari laporan yang selesai bulan ini.
  final int poinBulanan;

  Profile copyWith({
    UserRole? role,
    int? poin,
    int? poinMingguan,
    int? poinBulanan,
  }) => Profile(
    id: id,
    nama: nama,
    role: role ?? this.role,
    poin: poin ?? this.poin,
    poinMingguan: poinMingguan ?? this.poinMingguan,
    poinBulanan: poinBulanan ?? this.poinBulanan,
  );

  /// Ubah profil menjadi peta yang bisa disimpan (misalnya ke SQLite atau
  /// SharedPreferences).
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'nama': nama,
        'role': role.name,
        'poin': poin,
        'poin_mingguan': poinMingguan,
        'poin_bulanan': poinBulanan,
      };

  /// Baca profil dari peta hasil penyimpanan.
  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
        id: (map['id'] as String?) ?? '',
        nama: (map['nama'] as String?) ?? '',
        role: userRoleDariTeks(map['role']),
        poin: (map['poin'] as num?)?.toInt() ?? 0,
        poinMingguan: (map['poin_mingguan'] as num?)?.toInt() ?? 0,
        poinBulanan: (map['poin_bulanan'] as num?)?.toInt() ?? 0,
      );
}
