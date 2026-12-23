import 'package:saber/domain/report_status.dart';

/// Baca status laporan dari teks hasil penyimpanan atau database.
///
/// Teks yang tidak dikenal dianggap `dilaporkan`.
ReportStatus reportStatusDariTeks(Object? teks) {
  for (final MapEntry<ReportStatus, String> e in reportStatusLabels.entries) {
    if (e.value == teks || e.key.name == teks) return e.key;
  }
  return ReportStatus.dilaporkan;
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

  /// Ubah laporan menjadi peta yang bisa disimpan (misalnya ke SQLite atau
  /// SharedPreferences).
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'pelapor_id': pelaporId,
        'lat': lat,
        'lon': lon,
        'keterangan': keterangan,
        'status': status.name,
        'dibuat_pada': dibuatPada.toIso8601String(),
        'alamat': alamat,
        'jenis_sampah': jenisSampah,
        'foto_url': fotoUrl,
        'selesai_pada': selesaiPada?.toIso8601String(),
        'ai_label': aiLabel,
        'ai_skor': aiSkor,
        'petugas_id': petugasId,
      };

  /// Baca laporan dari peta hasil penyimpanan.
  factory Report.fromMap(Map<String, dynamic> map) => Report(
        id: (map['id'] as String?) ?? '',
        pelaporId: (map['pelapor_id'] as String?) ?? '',
        lat: (map['lat'] as num?)?.toDouble() ?? 0,
        lon: (map['lon'] as num?)?.toDouble() ?? 0,
        keterangan: (map['keterangan'] as String?) ?? '',
        status: reportStatusDariTeks(map['status']),
        dibuatPada: _waktuDariTeks(map['dibuat_pada']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        alamat: map['alamat'] as String?,
        jenisSampah: map['jenis_sampah'] as String?,
        fotoUrl: map['foto_url'] as String?,
        selesaiPada: _waktuDariTeks(map['selesai_pada']),
        aiLabel: map['ai_label'] as String?,
        aiSkor: (map['ai_skor'] as num?)?.toDouble(),
        petugasId: map['petugas_id'] as String?,
      );

  /// Baca waktu ISO, null kalau kosong atau rusak.
  static DateTime? _waktuDariTeks(Object? teks) {
    if (teks is! String || teks.isEmpty) return null;
    return DateTime.tryParse(teks);
  }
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

  /// Ubah log status menjadi peta yang bisa disimpan.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'laporan_id': laporanId,
        'dari_status': dariStatus.name,
        'ke_status': keStatus.name,
        'oleh': oleh,
        'waktu': waktu.toIso8601String(),
      };

  /// Baca log status dari peta hasil penyimpanan.
  factory ReportStatusLog.fromMap(Map<String, dynamic> map) => ReportStatusLog(
        id: (map['id'] as String?) ?? '',
        laporanId: (map['laporan_id'] as String?) ?? '',
        dariStatus: reportStatusDariTeks(map['dari_status']),
        keStatus: reportStatusDariTeks(map['ke_status']),
        oleh: (map['oleh'] as String?) ?? '',
        waktu: DateTime.tryParse((map['waktu'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}
