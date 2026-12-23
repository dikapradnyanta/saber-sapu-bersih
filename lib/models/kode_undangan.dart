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

  /// Ubah kode undangan menjadi peta yang bisa disimpan.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'kode': kode,
        'dibuat_oleh': dibuatOleh,
        'kedaluwarsa_pada': kedaluwarsaPada.toIso8601String(),
        'dipakai_oleh': dipakaiOleh,
        'dipakai_pada': dipakaiPada?.toIso8601String(),
        'wilayah': wilayah,
        'kuota': kuota,
        'terpakai': terpakai,
        'status': status.name,
      };

  /// Baca kode undangan dari peta hasil penyimpanan.
  factory InviteCode.fromMap(Map<String, dynamic> map) => InviteCode(
        kode: (map['kode'] as String?) ?? '',
        dibuatOleh: (map['dibuat_oleh'] as String?) ?? '',
        kedaluwarsaPada:
            DateTime.tryParse((map['kedaluwarsa_pada'] as String?) ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0),
        dipakaiOleh: map['dipakai_oleh'] as String?,
        dipakaiPada: DateTime.tryParse((map['dipakai_pada'] as String?) ?? ''),
        wilayah: map['wilayah'] as String?,
        kuota: (map['kuota'] as num?)?.toInt() ?? 1,
        terpakai: (map['terpakai'] as num?)?.toInt() ?? 0,
        status: KodeStatus.values.firstWhere(
          (KodeStatus s) => s.name == map['status'],
          orElse: () => KodeStatus.aktif,
        ),
      );
}
