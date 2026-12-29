import 'dart:typed_data';

import 'package:saber/domain/report_status.dart';
import 'package:saber/models/laporan.dart';

/// Akses data laporan sampah liar.
abstract interface class LaporanRepository {
  Future<List<Report>> daftarLaporan();

  /// Stream yang memberi tahu setiap ada perubahan laporan.
  ///
  /// Dipakai peta petugas supaya marker langsung ikut berubah tanpa perlu
  /// memuat ulang halaman.
  Stream<void> watchLaporan();

  Future<List<Report>> laporanSaya(String pelaporId);

  /// Membuat laporan baru.
  ///
  /// Lempar [DuplicateReportException] kalau ada laporan lain yang dianggap
  /// duplikat, dan [InvalidStatusTransitionException] kalau perpindahan
  /// status tidak diizinkan.
  Future<Report> kirimLaporan({
    required String pelaporId,
    required double lat,
    required double lon,
    required String keterangan,
    String? alamat,
    String? jenisSampah,
    String? fotoUrl,
    String? aiLabel,
    double? aiSkor,
  });

  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
    Uint8List? fotoBuktiBytes,
  });

  Future<List<ReportStatusLog>> statusLog(String laporanId);

  /// Hapus laporan.
  ///
  /// Dipakai warga untuk membatalkan laporan yang salah kirim.
  Future<void> hapusLaporan(String laporanId);
}
