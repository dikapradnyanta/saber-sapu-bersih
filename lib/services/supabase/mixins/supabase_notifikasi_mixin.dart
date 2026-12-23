import 'package:saber/domain/report_status.dart';
import 'package:saber/models/laporan.dart';
import 'package:saber/models/notifikasi.dart';
import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Notifikasi dalam aplikasi.
///
/// Notifikasi diturunkan dari log status laporan sendiri dan status
/// pengajuan petugas, jadi tidak butuh tabel notifikasi terpisah.
mixin SupabaseNotifikasiMixin on SupabaseSaberState {
  @override
  Future<List<Notifikasi>> daftarNotifikasi(String userId) async {
    final List<Report> laporan = await laporanSaya(userId);
    final List<Notifikasi> hasil = <Notifikasi>[];

    for (final Report laporan in laporan) {
      final List<ReportStatusLog> log = await statusLog(laporan.id);
      for (final ReportStatusLog l in log) {
        hasil.add(
          Notifikasi(
            id: 'log-${l.id}',
            userId: userId,
            judul: 'Laporan ${laporan.id.substring(0, 8)}',
            pesan: 'Status laporan berubah ke ${reportStatusLabels[l.keStatus]}',
            waktu: l.waktu,
            jenis: l.keStatus == ReportStatus.selesai
                ? NotifikasiJenis.poin
                : NotifikasiJenis.laporan,
            badge: l.keStatus == ReportStatus.selesai ? '+10 poin' : null,
          ),
        );
      }
    }

    final PetugasApplication? pengajuan = await pengajuanPetugas(userId);
    if (pengajuan != null) {
      hasil.add(
        Notifikasi(
          id: 'pengajuan-${pengajuan.id}',
          userId: userId,
          judul: 'Pengajuan sebagai petugas',
          pesan: 'Status pengajuanmu: ${pengajuanStatusLabels[pengajuan.status]}',
          waktu: pengajuan.dibuatPada,
          jenis: NotifikasiJenis.petugas,
        ),
      );
    }

    hasil.sort((Notifikasi a, Notifikasi b) => b.waktu.compareTo(a.waktu));
    return hasil;
  }

  /// Shortcut: belum ada tabel notifikasi, jadi status baca tidak disimpan.
  /// Kalau notifikasi jadi tabel sendiri, simpan di sana.
  @override
  Future<void> tandaiNotifikasiDibaca(String userId) async {}
}
