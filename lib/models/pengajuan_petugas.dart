/// Status pengajuan sebagai petugas.
enum PengajuanStatus { menunggu, disetujui, ditolak }

/// Label status pengajuan.
const Map<PengajuanStatus, String> pengajuanStatusLabels = {
  PengajuanStatus.menunggu: 'Menunggu',
  PengajuanStatus.disetujui: 'Disetujui',
  PengajuanStatus.ditolak: 'Ditolak',
};

/// Pengajuan sebagai petugas.
class PetugasApplication {
  const PetugasApplication({
    required this.id,
    required this.userId,
    required this.namaLengkap,
    required this.instansi,
    required this.noHp,
    required this.noIdentitas,
    required this.alasan,
    required this.status,
    required this.dibuatPada,
    this.dokumenUrl,
    this.catatanAdmin,
    this.diprosesOleh,
    this.diprosesPada,
  });

  final String id;
  final String userId;
  final String namaLengkap;
  final String instansi;
  final String noHp;
  final String noIdentitas;
  final String alasan;
  final PengajuanStatus status;
  final DateTime dibuatPada;
  final String? dokumenUrl;
  final String? catatanAdmin;
  final String? diprosesOleh;
  final DateTime? diprosesPada;

  /// Ubah pengajuan menjadi peta yang bisa disimpan.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'nama_lengkap': namaLengkap,
        'instansi': instansi,
        'no_hp': noHp,
        'no_identitas': noIdentitas,
        'alasan': alasan,
        'status': status.name,
        'dibuat_pada': dibuatPada.toIso8601String(),
        'dokumen_url': dokumenUrl,
        'catatan_admin': catatanAdmin,
        'diproses_oleh': diprosesOleh,
        'diproses_pada': diprosesPada?.toIso8601String(),
      };

  /// Baca pengajuan dari peta hasil penyimpanan.
  factory PetugasApplication.fromMap(Map<String, dynamic> map) =>
      PetugasApplication(
        id: (map['id'] as String?) ?? '',
        userId: (map['user_id'] as String?) ?? '',
        namaLengkap: (map['nama_lengkap'] as String?) ?? '',
        instansi: (map['instansi'] as String?) ?? '',
        noHp: (map['no_hp'] as String?) ?? '',
        noIdentitas: (map['no_identitas'] as String?) ?? '',
        alasan: (map['alasan'] as String?) ?? '',
        status: PengajuanStatus.values.firstWhere(
          (PengajuanStatus s) => s.name == map['status'],
          orElse: () => PengajuanStatus.menunggu,
        ),
        dibuatPada: DateTime.tryParse((map['dibuat_pada'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        dokumenUrl: map['dokumen_url'] as String?,
        catatanAdmin: map['catatan_admin'] as String?,
        diprosesOleh: map['diproses_oleh'] as String?,
        diprosesPada: DateTime.tryParse(
          (map['diproses_pada'] as String?) ?? '',
        ),
      );
}
