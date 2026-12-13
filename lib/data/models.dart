import '../domain/report_status.dart';

/// Peran pengguna Saber.
enum UserRole { warga, petugas, admin }

/// Label peran yang tampil di layar.
const Map<UserRole, String> userRoleLabels = {
  UserRole.warga: 'Warga',
  UserRole.petugas: 'Petugas',
  UserRole.admin: 'Admin',
};

/// Profil pengguna. `id` sama dengan id akun Supabase.
class Profile {
  const Profile({
    required this.id,
    required this.nama,
    required this.role,
    this.poin = 0,
  });

  final String id;
  final String nama;
  final UserRole role;
  final int poin;

  Profile copyWith({UserRole? role, int? poin}) => Profile(
    id: id,
    nama: nama,
    role: role ?? this.role,
    poin: poin ?? this.poin,
  );
}

/// Satu laporan sampah liar.
class Report {
  const Report({
    required this.id,
    required this.pelaporId,
    required this.lat,
    required this.lon,
    required this.keterangan,
    required this.status,
    required this.dibuatPada,
    this.alamat,
    this.jenisSampah,
    this.fotoUrl,
    this.selesaiPada,
    this.aiLabel,
    this.aiSkor,
    this.petugasId,
  });

  final String id;
  final String pelaporId;
  final double lat;
  final double lon;
  final String keterangan;
  final ReportStatus status;
  final DateTime dibuatPada;

  /// Nama jalan atau lokasi yang dibaca pengguna, contoh "Jl. Tukad Yeh Aya".
  final String? alamat;

  /// Kategori sampah, contoh "Rumah Tangga".
  final String? jenisSampah;
  final String? fotoUrl;
  final DateTime? selesaiPada;
  final String? aiLabel;
  final double? aiSkor;

  /// Id petugas yang ditugaskan menangani laporan ini.
  final String? petugasId;

  Report copyWith({
    ReportStatus? status,
    DateTime? selesaiPada,
    String? petugasId,
  }) => Report(
    id: id,
    pelaporId: pelaporId,
    lat: lat,
    lon: lon,
    keterangan: keterangan,
    status: status ?? this.status,
    dibuatPada: dibuatPada,
    alamat: alamat,
    jenisSampah: jenisSampah,
    fotoUrl: fotoUrl,
    selesaiPada: selesaiPada ?? this.selesaiPada,
    aiLabel: aiLabel,
    aiSkor: aiSkor,
    petugasId: petugasId ?? this.petugasId,
  );
}

/// Riwayat perubahan status laporan.
class ReportStatusLog {
  const ReportStatusLog({
    required this.id,
    required this.laporanId,
    required this.dariStatus,
    required this.keStatus,
    required this.oleh,
    required this.waktu,
  });

  final String id;
  final String laporanId;
  final ReportStatus dariStatus;
  final ReportStatus keStatus;
  final String oleh;
  final DateTime waktu;
}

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
}

/// Ringkasan angka untuk dashboard admin.
class RingkasanAdmin {
  const RingkasanAdmin({
    required this.jumlahPetugas,
    required this.jumlahKontributor,
    required this.pengajuanMenunggu,
  });

  /// Jumlah profil dengan peran petugas.
  final int jumlahPetugas;

  /// Jumlah warga yang pernah mengirim minimal satu laporan.
  final int jumlahKontributor;

  /// Jumlah pengajuan petugas yang masih menunggu.
  final int pengajuanMenunggu;
}

/// Status kode undangan di panel admin.
enum KodeStatus { aktif, dicabut, arsip }

/// Label status kode undangan.
const Map<KodeStatus, String> kodeStatusLabels = {
  KodeStatus.aktif: 'Aktif',
  KodeStatus.dicabut: 'Dicabut',
  KodeStatus.arsip: 'Diarsipkan',
};

/// Kode undangan petugas: punya wilayah, kuota, dan masa berlaku.
class InviteCode {
  const InviteCode({
    required this.kode,
    required this.dibuatOleh,
    required this.kedaluwarsaPada,
    this.dipakaiOleh,
    this.dipakaiPada,
    this.wilayah,
    this.kuota = 1,
    this.terpakai = 0,
    this.status = KodeStatus.aktif,
  });

  final String kode;
  final String dibuatOleh;
  final DateTime kedaluwarsaPada;
  final String? dipakaiOleh;
  final DateTime? dipakaiPada;

  /// Wilayah penugasan kode, contoh "Denpasar Selatan".
  final String? wilayah;

  /// Berapa akun yang boleh memakai kode ini.
  final int kuota;

  /// Berapa akun yang sudah memakai kode ini.
  final int terpakai;

  /// Status kode: aktif, dicabut, atau diarsipkan.
  final KodeStatus status;

  /// Sisa kuota yang belum dipakai.
  int get sisaKuota => (kuota - terpakai).clamp(0, kuota);

  /// True kalau kode masih bisa dipakai.
  bool bisaDipakai(DateTime now) =>
      status == KodeStatus.aktif &&
      kedaluwarsaPada.isAfter(now) &&
      terpakai < kuota;

  InviteCode copyWith({
    String? dipakaiOleh,
    DateTime? dipakaiPada,
    int? terpakai,
    KodeStatus? status,
  }) => InviteCode(
    kode: kode,
    dibuatOleh: dibuatOleh,
    kedaluwarsaPada: kedaluwarsaPada,
    dipakaiOleh: dipakaiOleh ?? this.dipakaiOleh,
    dipakaiPada: dipakaiPada ?? this.dipakaiPada,
    wilayah: wilayah,
    kuota: kuota,
    terpakai: terpakai ?? this.terpakai,
    status: status ?? this.status,
  );
}

/// Jenis notifikasi, dipakai untuk memilih ikon di layar.
enum NotifikasiJenis { laporan, poin, petugas, peringkat }

/// Notifikasi dalam aplikasi untuk pengguna.
class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.userId,
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.jenis,
    this.badge,
    this.dibaca = false,
  });

  final String id;
  final String userId;
  final String judul;
  final String pesan;
  final DateTime waktu;
  final NotifikasiJenis jenis;

  /// Label kecil di kanan, contoh "+10 poin".
  final String? badge;

  /// True kalau notifikasi sudah dibaca pengguna.
  final bool dibaca;

  Notifikasi copyWith({bool? dibaca}) => Notifikasi(
    id: id,
    userId: userId,
    judul: judul,
    pesan: pesan,
    waktu: waktu,
    jenis: jenis,
    badge: badge,
    dibaca: dibaca ?? this.dibaca,
  );
}
