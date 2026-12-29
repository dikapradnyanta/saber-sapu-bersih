import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:saber/domain/report_status.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/models/laporan.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Operasi laporan sampah liar.
mixin SupabaseLaporanMixin on SupabaseSaberState {
  @override
  Future<List<Report>> daftarLaporan() async {
    final List<Map<String, dynamic>> baris =
        await client.from('laporan_dengan_status').select();
    return Future.wait(baris.map(_laporanDariBaris));
  }

  @override
  Stream<void> watchLaporan() {
    // Satu channel dipakai bersama; perubahan di reports atau report_status_log
    // maupun mutasi lokal langsung memicu pembaruan UI.
    final StreamController<void> kontrol = StreamController<void>.broadcast();
    final StreamSubscription<void> subLokal =
        perubahanLaporanLokal.stream.listen((_) {
      if (!kontrol.isClosed) kontrol.add(null);
    });
    final sb.RealtimeChannel channel = client.channel('saber-laporan')
      ..onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: 'reports',
        callback: (sb.PostgresChangePayload _) {
          if (!kontrol.isClosed) kontrol.add(null);
        },
      )
      ..onPostgresChanges(
        event: sb.PostgresChangeEvent.all,
        schema: 'public',
        table: 'report_status_log',
        callback: (sb.PostgresChangePayload _) {
          if (!kontrol.isClosed) kontrol.add(null);
        },
      )
      ..subscribe();

    kontrol.onCancel = () async {
      await subLokal.cancel();
      await client.removeChannel(channel);
      await kontrol.close();
    };
    return kontrol.stream;
  }

  @override
  Future<List<Report>> laporanSaya(String pelaporId) async {
    final List<Map<String, dynamic>> baris =
        await client.from('laporan_dengan_status').select().eq('pelapor_id', pelaporId);
    return Future.wait(baris.map(_laporanDariBaris));
  }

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
    final String uid = client.auth.currentUser?.id ?? pelaporId;
    final String fotoPath = await _unggahFoto(uid, fotoUrl);

    try {
      final Map<String, dynamic> baris = await client
          .from('reports')
          .insert({
            'foto_path': fotoPath,
            'keterangan': keterangan,
            'alamat': alamat,
            'jenis_sampah': jenisSampah,
            'latitude': lat,
            'longitude': lon,
            'ai_label': aiLabel,
            'ai_skor': aiSkor,
          })
          .select()
          .single();
      final Report hasil = await _laporanDariBaris(baris);
      perubahanLaporanLokal.add(null);
      return hasil;
    } on sb.PostgrestException catch (e) {
      if (e.code == 'SB001') {
        throw DuplicateReportException(
          distanceMeters: _jarakDariPesan(e.message),
        );
      }
      rethrow;
    }
  }

  @override
  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
    Uint8List? fotoBuktiBytes,
  }) async {
    try {
      if (fotoBuktiBytes != null && fotoBuktiBytes.isNotEmpty) {
        final String? uid = client.auth.currentUser?.id;
        if (uid != null && uid.isNotEmpty) {
          final String nama =
              '$uid/bukti-$laporanId-${DateTime.now().millisecondsSinceEpoch}.jpg';
          await client.storage.from('laporan').uploadBinary(
            nama,
            fotoBuktiBytes,
            fileOptions: const sb.FileOptions(contentType: 'image/jpeg'),
          );
        }
      }
      final Map<String, dynamic> baris = await client
          .from('reports')
          .update({'status': reportStatusLabels[status]})
          .eq('id', laporanId)
          .select()
          .single();
      final Report hasil = await _laporanDariBaris(baris);
      perubahanLaporanLokal.add(null);
      return hasil;
    } on sb.PostgrestException catch (e) {
      if (e.code == 'SB002') {
        throw InvalidStatusTransitionException(
          dari: await _statusSekarang(laporanId),
          ke: status,
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<ReportStatusLog>> statusLog(String laporanId) async {
    final List<Map<String, dynamic>> baris =
        await client
            .from('report_status_log')
            .select()
            .eq('report_id', laporanId)
            .order('diubah_pada', ascending: false);
    return baris
        .map((Map<String, dynamic> b) => ReportStatusLog(
              id: '${b['id']}',
              laporanId: b['report_id'] as String,
              dariStatus: _statusDariTeks(b['status_lama'] as String?),
              keStatus: _statusDariTeks(b['status_baru'] as String?),
              oleh: (b['diubah_oleh'] as String?) ?? '',
              waktu: DateTime.parse(b['diubah_pada'] as String).toLocal(),
            ))
        .toList();
  }

  @override
  Future<void> hapusLaporan(String laporanId) async {
    await client.from('reports').delete().eq('id', laporanId);
    perubahanLaporanLokal.add(null);
  }

  Future<Report> _laporanDariBaris(Map<String, dynamic> baris) async {
    final String? fotoPath = baris['foto_path'] as String?;
    return Report(
      id: baris['id'] as String,
      pelaporId: baris['pelapor_id'] as String,
      lat: (baris['latitude'] as num).toDouble(),
      lon: (baris['longitude'] as num).toDouble(),
      keterangan: (baris['keterangan'] as String?) ?? '',
      status: _statusDariTeks(baris['status'] as String?),
      dibuatPada: DateTime.parse(baris['dibuat_pada'] as String).toLocal(),
      alamat: baris['alamat'] as String?,
      jenisSampah: baris['jenis_sampah'] as String?,
      fotoUrl: await _urlFoto(fotoPath),
      selesaiPada: baris['selesai_pada'] == null
          ? null
          : DateTime.parse(baris['selesai_pada'] as String).toLocal(),
      aiLabel: baris['ai_label'] as String?,
      aiSkor: (baris['ai_skor'] as num?)?.toDouble(),
      petugasId: baris['petugas_id'] as String?,
    );
  }

  /// Path cadangan untuk laporan tanpa foto.
  static const String _fotoCadangan = 'tanpa-foto.jpg';

  Future<String?> _urlFoto(String? path) async {
    if (path == null || path.isEmpty) return null;
    // Laporan tanpa foto memakai path cadangan yang memang tidak ada di
    // bucket, jadi tidak perlu meminta signed URL.
    if (path.endsWith(_fotoCadangan)) return null;
    try {
      return await client.storage.from('laporan').createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }

  static ReportStatus _statusDariTeks(String? teks) {
    for (final MapEntry<ReportStatus, String> e in reportStatusLabels.entries) {
      if (e.value == teks) return e.key;
    }
    return ReportStatus.dilaporkan;
  }

  /// Unggah foto ke bucket privat `laporan` dengan path `{user_id}/{nama_file}`.
  Future<String> _unggahFoto(String uid, String? fotoUrl) async {
    if (fotoUrl == null || fotoUrl.isEmpty) {
      return '$uid/$_fotoCadangan';
    }
    try {
      final File berkas = File(fotoUrl);
      if (!berkas.existsSync()) return '$uid/$_fotoCadangan';
      final String nama = '$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage.from('laporan').uploadBinary(
        nama,
        berkas.readAsBytesSync(),
        fileOptions: const sb.FileOptions(contentType: 'image/jpeg'),
      );
      return nama;
    } catch (_) {
      return '$uid/$_fotoCadangan';
    }
  }

  /// Ambil angka meter dari pesan error duplikat database.
  static double _jarakDariPesan(String pesan) {
    final Match? cocok =
        RegExp(r'(\d+(?:[.,]\d+)?)\s*m\b').firstMatch(pesan.toLowerCase());
    if (cocok == null) return 0;
    return double.tryParse(cocok.group(1)!.replaceAll(',', '.')) ?? 0;
  }

  /// Status laporan saat ini, dipakai untuk pesan error transisi.
  Future<ReportStatus> _statusSekarang(String laporanId) async {
    try {
      final Map<String, dynamic>? baris = await client
          .from('reports')
          .select('status')
          .eq('id', laporanId)
          .maybeSingle();
      return _statusDariTeks(baris?['status'] as String?);
    } catch (_) {
      return ReportStatus.dilaporkan;
    }
  }
}
