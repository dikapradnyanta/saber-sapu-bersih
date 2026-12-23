import 'dart:async';

import 'package:saber/services/local/penyimpanan_lokal.dart';
import 'package:saber/models/kode_undangan.dart';
import 'package:saber/models/laporan.dart';
import 'package:saber/models/notifikasi.dart';
import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/admin_repository.dart';
import 'package:saber/services/repositories/auth_repository.dart';
import 'package:saber/services/repositories/kode_undangan_repository.dart';
import 'package:saber/services/repositories/laporan_repository.dart';
import 'package:saber/services/repositories/notifikasi_repository.dart';
import 'package:saber/services/repositories/pengajuan_repository.dart';
import 'package:saber/services/repositories/profil_repository.dart';

/// Keadaan bersama repository palsu.
///
/// Field-nya sengaja tanpa garis bawah supaya mixin per domain di folder ini
/// bisa memakainya. Data hanya hidup di memori: tidak pernah dikirim ke
/// Supabase dan tidak pernah ditulis ke berkas SQL.
abstract class FakeSaberState
    implements
        AuthRepository,
        ProfilRepository,
        LaporanRepository,
        PengajuanRepository,
        NotifikasiRepository,
        KodeUndanganRepository,
        AdminRepository {
  FakeSaberState({DateTime Function()? clock, this.penyimpanan})
      : clock = clock ?? DateTime.now;

  /// Jam yang dipakai seluruh operasi, bisa diganti saat test.
  final DateTime Function() clock;

  /// Penyimpanan di perangkat, null kalau tidak dipakai (misalnya di test).
  final PenyimpananLokal? penyimpanan;

  final List<Profile> profiles = [];
  final List<Report> reports = [];
  final List<ReportStatusLog> logs = [];
  final List<PetugasApplication> pengajuan = [];
  final List<InviteCode> kodeUndangan = [];
  final List<Notifikasi> notifikasi = [];

  /// Stream yang memberi tahu ada perubahan laporan.
  final StreamController<void> perubahanLaporan = StreamController<void>.broadcast();

  /// Akun yang sedang masuk, null kalau belum login.
  Profile? pengguna;

  int counter = 0;

  /// Nomor urut laporan, dipakai sebagai nomor tiket (#SBR-0482).
  int nomorLaporan = 482;

  /// Id baru untuk log, pengajuan, dan sejenisnya.
  String idBaru(String prefix) => '$prefix-${++counter}';

  /// Muat laporan yang sebelumnya tersimpan di perangkat.
  ///
  /// Laporan yang sama id-nya ditimpa, laporan baru ditambahkan. Dipanggil
  /// sekali saat aplikasi dibuka supaya data lama tidak hilang.
  Future<void> pulihkanDataLokal() async {
    final PenyimpananLokal? simpan = penyimpanan;
    if (simpan == null) return;
    final List<Report> tersimpan = await simpan.bacaLaporan();
    for (final Report r in tersimpan) {
      final int index = reports.indexWhere((Report x) => x.id == r.id);
      if (index >= 0) {
        reports[index] = r;
      } else {
        reports.add(r);
      }
    }
  }

  /// Simpan laporan ke perangkat.
  Future<void> simpanDataLokal() async {
    final PenyimpananLokal? simpan = penyimpanan;
    if (simpan == null) return;
    await simpan.simpanLaporan(reports);
  }
}
