import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';

/// Angka dan turunan data untuk panel admin.
///
/// Semua dihitung dari daftar laporan, jadi tidak butuh query tambahan.
class AdminStats {
  const AdminStats({
    required this.total,
    required this.tuntas,
    required this.diakut,
    required this.terlambat,
    required this.perluTindakan,
    required this.laporanPerHari,
    required this.labelHari,
    required this.rataRespons,
    required this.petaEskalasi,
  });

  /// Jumlah seluruh laporan.
  final int total;

  /// Laporan berstatus Selesai.
  final int tuntas;

  /// Laporan berstatus Diangkut.
  final int diakut;

  /// Laporan lewat SLA 48 jam dan belum selesai.
  final int terlambat;

  /// Laporan yang masih butuh tindakan petugas.
  final int perluTindakan;

  /// Jumlah laporan per hari untuk 7 hari terakhir.
  final List<int> laporanPerHari;

  /// Label hari untuk grafik, contoh "S", "R".
  final List<String> labelHari;

  /// Rata-rata waktu penyelesaian laporan selesai.
  final Duration? rataRespons;

  /// Laporan terlambat, untuk kartu eskalasi dan peta.
  final List<Report> petaEskalasi;

  /// Persen laporan yang sudah tuntas.
  double get persenTuntas => total == 0 ? 0 : (tuntas / total) * 100;
}

/// Hitung angka panel admin dari daftar laporan.
AdminStats hitungAdminStats({
  required List<Report> laporan,
  DateTime? sekarang,
}) {
  final DateTime now = sekarang ?? DateTime.now();

  final List<Report> terlambatList = laporan
      .where((Report r) => isOverdue(
            dibuatPada: r.dibuatPada,
            now: now,
            status: r.status,
          ))
      .toList();

  final List<Report> selesai = laporan
      .where((Report r) => r.status == ReportStatus.selesai)
      .toList();

  Duration? rataRespons;
  if (selesai.isNotEmpty) {
    final int totalDetik = selesai.fold<int>(0, (int a, Report r) {
      final DateTime? akhir = r.selesaiPada;
      if (akhir == null) return a;
      return a + akhir.difference(r.dibuatPada).inSeconds;
    });
    if (totalDetik > 0) {
      rataRespons = Duration(seconds: totalDetik ~/ selesai.length);
    }
  }

  // Grafik 7 hari terakhir, dari hari terlama ke hari ini.
  final List<int> perHari = List<int>.filled(7, 0);
  final List<String> label = List<String>.filled(7, '');
  const List<String> huruf = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
  for (int i = 0; i < 7; i++) {
    final DateTime hari = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: 6 - i));
    label[i] = huruf[hari.weekday - 1];
    perHari[i] = laporan
        .where((Report r) =>
            r.dibuatPada.year == hari.year &&
            r.dibuatPada.month == hari.month &&
            r.dibuatPada.day == hari.day)
        .length;
  }

  return AdminStats(
    total: laporan.length,
    tuntas: selesai.length,
    diakut:
        laporan.where((Report r) => r.status == ReportStatus.diangkut).length,
    terlambat: terlambatList.length,
    perluTindakan: laporan
        .where((Report r) =>
            r.status == ReportStatus.dilaporkan ||
            r.status == ReportStatus.diverifikasi)
        .length,
    laporanPerHari: perHari,
    labelHari: label,
    rataRespons: rataRespons,
    petaEskalasi: terlambatList,
  );
}

/// Nama kecamatan dari titik koordinat.
///
/// shortcut: pemetaan kasar per kuadran Kota Denpasar, karena tabel laporan
/// belum punya kolom kecamatan. Upgrade kalau ada kolom wilayah atau
/// layanan geocoding.
String boroughDariTitik(double lat, double lon) {
  if (lat <= -8.70) return 'Denpasar Selatan';
  if (lat >= -8.65) return 'Denpasar Utara';
  if (lon >= 115.24) return 'Denpasar Timur';
  return 'Denpasar Barat';
}

/// Daftar kecamatan yang dipakai di filter dan analitik.
const List<String> boroughDenpasar = [
  'Denpasar Selatan',
  'Denpasar Barat',
  'Denpasar Timur',
  'Denpasar Utara',
];

/// Jumlah laporan per borough.
Map<String, int> laporanPerBorough(List<Report> laporan) {
  final Map<String, int> hasil = <String, int>{
    for (final String b in boroughDenpasar) b: 0,
  };
  for (final Report r in laporan) {
    final String borough = boroughDariTitik(r.lat, r.lon);
    hasil[borough] = (hasil[borough] ?? 0) + 1;
  }
  return hasil;
}
