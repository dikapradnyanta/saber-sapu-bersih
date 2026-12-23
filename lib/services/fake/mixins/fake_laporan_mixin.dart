import 'dart:typed_data';

import 'package:saber/core/formatters.dart';
import 'package:saber/domain/duplicate.dart';
import 'package:saber/domain/points.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models/laporan.dart';
import 'package:saber/models/notifikasi.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Operasi laporan sampah liar, versi in-memory.
mixin FakeLaporanMixin on FakeSaberState {
  @override
  Future<List<Report>> daftarLaporan() async => List.unmodifiable(reports);

  @override
  Stream<void> watchLaporan() => perubahanLaporan.stream;

  @override
  Future<List<Report>> laporanSaya(String pelaporId) async => List.unmodifiable(
        reports.where((Report r) => r.pelaporId == pelaporId),
      );

  @override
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
  }) async {
    final DateTime now = clock();

    final DuplicateMatch? duplikat = findDuplicate(
      calon: LokasiLaporan(lat: lat, lon: lon, dibuatPada: now),
      existing: reports.map(
        (Report r) => LokasiLaporan(lat: r.lat, lon: r.lon, dibuatPada: r.dibuatPada),
      ),
      now: now,
    );
    if (duplikat != null) {
      throw DuplicateReportException(distanceMeters: duplikat.distanceMeters);
    }

    final Report laporan = Report(
      id: 'laporan-${nomorLaporan++}',
      pelaporId: pelaporId,
      lat: lat,
      lon: lon,
      keterangan: keterangan,
      status: ReportStatus.dilaporkan,
      dibuatPada: now,
      alamat: alamat,
      jenisSampah: jenisSampah,
      fotoUrl: fotoUrl,
      aiLabel: aiLabel,
      aiSkor: aiSkor,
    );
    reports.add(laporan);
    perubahanLaporan.add(null);
    await simpanDataLokal();
    return laporan;
  }

  @override
  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
    Uint8List? fotoBuktiBytes,
  }) async {
    final int index = reports.indexWhere((Report r) => r.id == laporanId);
    if (index < 0) {
      throw StateError('Laporan $laporanId tidak ditemukan');
    }

    final Report lama = reports[index];
    if (!canTransition(lama.status, status)) {
      throw InvalidStatusTransitionException(dari: lama.status, ke: status);
    }

    final DateTime now = clock();
    final Report baru = lama.copyWith(
      status: status,
      selesaiPada: status == ReportStatus.selesai ? now : lama.selesaiPada,
    );
    reports[index] = baru;
    perubahanLaporan.add(null);

    final ReportStatusLog log = ReportStatusLog(
      id: idBaru('log'),
      laporanId: laporanId,
      dariStatus: lama.status,
      keStatus: status,
      oleh: lama.pelaporId,
      waktu: now,
    );
    logs.add(log);

    notifikasi.add(
      Notifikasi(
        id: 'notif-${log.id}',
        userId: lama.pelaporId,
        judul: 'Laporan ${nomorTiket(laporanId)}',
        pesan: 'Status laporan berubah ke ${reportStatusLabels[status]}',
        waktu: now,
        jenis: status == ReportStatus.selesai
            ? NotifikasiJenis.poin
            : NotifikasiJenis.laporan,
        badge: status == ReportStatus.selesai ? '+10 poin' : null,
      ),
    );

    final int poin = pointsForTransition(lama.status, status);
    if (poin > 0) {
      final int profilIndex = profiles.indexWhere(
        (Profile p) => p.id == lama.pelaporId,
      );
      if (profilIndex >= 0) {
        final Profile p = profiles[profilIndex];
        profiles[profilIndex] = p.copyWith(poin: p.poin + poin);
      }
    }

    await simpanDataLokal();
    return baru;
  }

  @override
  Future<void> hapusLaporan(String laporanId) async {
    reports.removeWhere((Report r) => r.id == laporanId);
    logs.removeWhere((ReportStatusLog l) => l.laporanId == laporanId);
    perubahanLaporan.add(null);
    await simpanDataLokal();
  }

  @override
  Future<List<ReportStatusLog>> statusLog(String laporanId) async =>
      List.unmodifiable(logs.where((ReportStatusLog l) => l.laporanId == laporanId));
}
