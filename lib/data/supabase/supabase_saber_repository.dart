import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../domain/report_status.dart';
import '../models.dart';
import '../repositories.dart';

/// Implementasi [SaberRepository] yang memakai Supabase.
///
/// Aturan bisnis ditegakkan database (RLS, trigger, fungsi), jadi kelas ini
/// hanya menerjemahkan baris tabel menjadi model dan sebaliknya.
class SupabaseSaberRepository implements SaberRepository {
  SupabaseSaberRepository({sb.SupabaseClient? client})
      : _client = client ?? sb.Supabase.instance.client;

  final sb.SupabaseClient _client;
  Profile? _pengguna;

  @override
  Profile? get penggunaSaatIni => _pengguna;

  /// Memulihkan sesi dari storage Supabase saat aplikasi dibuka lagi.
  Future<void> pulihkanSesi() async {
    final String? uid = _client.auth.currentUser?.id;
    if (uid == null) return;
    try {
      _pengguna = await _profilUser(uid);
    } catch (_) {
      _pengguna = null;
    }
  }

  // ---------- auth ----------

  @override
  Future<Profile> masuk({required String email, required String sandi}) async {
    try {
      final sb.AuthResponse res = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: sandi,
      );
      final sb.User? user = res.user;
      if (user == null) {
        throw const AuthException('Email atau kata sandi salah');
      }
      _pengguna = await _profilUser(user.id);
      return _pengguna!;
    } on AuthException {
      rethrow;
    } on sb.AuthException catch (e) {
      throw AuthException(e.message);
    } catch (_) {
      throw const AuthException('Gagal masuk. Cek email dan kata sandi.');
    }
  }

  @override
  Future<Profile> daftarAkun({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    if (nama.trim().isEmpty || email.trim().isEmpty || sandi.isEmpty) {
      throw const AuthException('Nama, email, dan kata sandi wajib diisi');
    }
    final sb.AuthResponse res = await _client.auth.signUp(
      email: email.trim(),
      password: sandi,
      data: {'nama': nama.trim()},
    );
    final sb.User? user = res.user;
    if (user == null) {
      throw const AuthException('Pendaftaran gagal. Coba lagi.');
    }
    if (res.session == null) {
      throw const AuthException(
        'Akun dibuat. Cek email untuk konfirmasi, lalu masuk.',
      );
    }
    _pengguna = await _profilUser(user.id);
    return _pengguna!;
  }

  @override
  Future<void> keluar() async {
    await _client.auth.signOut();
    _pengguna = null;
  }

  // ---------- profil ----------

  Future<Profile> _profilUser(String id) async {
    final Map<String, dynamic>? baris =
        await _client.from('profiles').select().eq('id', id).maybeSingle();
    if (baris == null) {
      throw const AuthException('Profil akun tidak ditemukan');
    }
    return _profilDariBaris(baris);
  }

  Profile _profilDariBaris(Map<String, dynamic> baris) => Profile(
        id: baris['id'] as String,
        nama: (baris['nama'] as String?) ?? '',
        role: _peranDariTeks(baris['role'] as String?),
        poin: (baris['poin'] as num?)?.toInt() ?? 0,
      );

  static UserRole _peranDariTeks(String? teks) => switch (teks) {
        'petugas' => UserRole.petugas,
        'admin' => UserRole.admin,
        _ => UserRole.warga,
      };

  @override
  Future<List<Profile>> daftarProfil() async {
    final UserRole? role = _pengguna?.role;
    if (role == UserRole.petugas || role == UserRole.admin) {
      // Petugas dan admin boleh membaca semua profil.
      final List<Map<String, dynamic>> baris =
          await _client.from('profiles').select();
      return baris.map(_profilDariBaris).toList();
    }
    // Warga hanya boleh melihat papan peringkat (view, bukan daftar profil).
    final List<Map<String, dynamic>> baris =
        await _client.from('papan_peringkat').select('id,nama,poin');
    return baris
        .map((Map<String, dynamic> b) => Profile(
              id: b['id'] as String,
              nama: (b['nama'] as String?) ?? '',
              role: UserRole.warga,
              poin: (b['poin'] as num?)?.toInt() ?? 0,
            ))
        .toList();
  }

  @override
  Future<Profile?> profil(String id) async {
    final Map<String, dynamic>? baris =
        await _client.from('profiles').select().eq('id', id).maybeSingle();
    return baris == null ? null : _profilDariBaris(baris);
  }

  // ---------- laporan ----------

  @override
  Future<List<Report>> daftarLaporan() async {
    final List<Map<String, dynamic>> baris =
        await _client.from('laporan_dengan_status').select();
    return Future.wait(baris.map(_laporanDariBaris));
  }

  @override
  Future<List<Report>> laporanSaya(String pelaporId) async {
    final List<Map<String, dynamic>> baris =
        await _client.from('laporan_dengan_status').select().eq('pelapor_id', pelaporId);
    return Future.wait(baris.map(_laporanDariBaris));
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

  Future<String?> _urlFoto(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      return _client.storage.from('laporan').createSignedUrl(path, 3600);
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
    final String uid = _client.auth.currentUser?.id ?? pelaporId;
    final String fotoPath = await _unggahFoto(uid, fotoUrl);

    try {
      final Map<String, dynamic> baris = await _client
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
      return await _laporanDariBaris(baris);
    } on sb.PostgrestException catch (e) {
      if (e.code == 'SB001') {
        throw DuplicateReportException(
          distanceMeters: _jarakDariPesan(e.message),
        );
      }
      rethrow;
    }
  }

  /// Unggah foto ke bucket privat `laporan` dengan path `{user_id}/{nama_file}`.
  Future<String> _unggahFoto(String uid, String? fotoUrl) async {
    if (fotoUrl == null || fotoUrl.isEmpty) {
      return '$uid/tanpa-foto.jpg';
    }
    try {
      final File berkas = File(fotoUrl);
      if (!berkas.existsSync()) return '$uid/tanpa-foto.jpg';
      final String nama = '$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage.from('lambar').uploadBinary(
        nama,
        berkas.readAsBytesSync(),
        fileOptions: const sb.FileOptions(contentType: 'image/jpeg'),
      );
      return nama;
    } catch (_) {
      return '$uid/tanpa-foto.jpg';
    }
  }

  /// Ambil angka meter dari pesan error duplikat database.
  static double _jarakDariPesan(String pesan) {
    final Match? cocok =
        RegExp(r'(\d+(?:[.,]\d+)?)\s*m\b').firstMatch(pesan.toLowerCase());
    if (cocok == null) return 0;
    return double.tryParse(cocok.group(1)!.replaceAll(',', '.')) ?? 0;
  }

  @override
  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
  }) async {
    try {
      final Map<String, dynamic> baris = await _client
          .from('reports')
          .update({'status': reportStatusLabels[status]})
          .eq('id', laporanId)
          .select()
          .single();
      return await _laporanDariBaris(baris);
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

  /// Status laporan saat ini, dipakai untuk pesan error transisi.
  Future<ReportStatus> _statusSekarang(String laporanId) async {
    try {
      final Map<String, dynamic>? baris = await _client
          .from('reports')
          .select('status')
          .eq('id', laporanId)
          .maybeSingle();
      return _statusDariTeks(baris?['status'] as String?);
    } catch (_) {
      return ReportStatus.dilaporkan;
    }
  }

  @override
  Future<List<ReportStatusLog>> statusLog(String laporanId) async {
    final List<Map<String, dynamic>> baris = await _client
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

  // ---------- pengajuan petugas ----------

  @override
  Future<PetugasApplication> ajukanPetugas({
    required String userId,
    required String namaLengkap,
    required String instansi,
    required String noHp,
    required String noIdentitas,
    required String alasan,
    String? dokumenUrl,
  }) async {
    final Map<String, dynamic> baris = await _client
        .from('petugas_applications')
        .insert({
          'nama_lengkap': namaLengkap,
          'instansi': instansi,
          'no_hp': noHp,
          'no_identitas': noIdentitas,
          'alasan': alasan,
          'dokumen_path': dokumenUrl,
        })
        .select()
        .single();
    return _pengajuanDariBaris(baris);
  }

  PetugasApplication _pengajuanDariBaris(Map<String, dynamic> baris) =>
      PetugasApplication(
        id: baris['id'] as String,
        userId: baris['user_id'] as String,
        namaLengkap: (baris['nama_lengkap'] as String?) ?? '',
        instansi: (baris['instansi'] as String?) ?? '',
        noHp: (baris['no_hp'] as String?) ?? '',
        noIdentitas: (baris['no_identitas'] as String?) ?? '',
        alasan: (baris['alasan'] as String?) ?? '',
        status: _statusPengajuanDariTeks(baris['status'] as String?),
        dibuatPada: DateTime.parse(baris['dibuat_pada'] as String).toLocal(),
        dokumenUrl: baris['dokumen_path'] as String?,
        catatanAdmin: baris['catatan_admin'] as String?,
        diprosesOleh: baris['diproses_oleh'] as String?,
        diprosesPada: baris['diproses_pada'] == null
            ? null
            : DateTime.parse(baris['diproses_pada'] as String).toLocal(),
      );

  static PengajuanStatus _statusPengajuanDariTeks(String? teks) => switch (teks) {
        'Disetujui' => PengajuanStatus.disetujui,
        'Ditolak' => PengajuanStatus.ditolak,
        _ => PengajuanStatus.menunggu,
      };

  @override
  Future<PetugasApplication?> pengajuanPetugas(String userId) async {
    final Map<String, dynamic>? baris = await _client
        .from('petugas_applications')
        .select()
        .eq('user_id', userId)
        .order('dibuat_pada', ascending: false)
        .limit(1)
        .maybeSingle();
    return baris == null ? null : _pengajuanDariBaris(baris);
  }

  @override
  Future<bool> pakaiKodeUndangan({
    required String kode,
    required String userId,
  }) async {
    try {
      await _client.rpc('pakai_kode_undangan', params: {'p_kode': kode.trim()});
      final Profile profil = await _profilUser(userId);
      _pengguna = profil;
      return true;
    } on sb.PostgrestException catch (e) {
      if (const {'SB011', 'SB012', 'SB013', 'SB014'}.contains(e.code)) {
        return false;
      }
      rethrow;
    }
  }

  // ---------- notifikasi ----------

  /// Notifikasi diturunkan dari log status laporan sendiri dan status
  /// pengajuan petugas, jadi tidak butuh tabel notifikasi terpisah.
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

  // ---------- admin ----------

  @override
  Future<List<PetugasApplication>> daftarPengajuanPetugas() async {
    final List<Map<String, dynamic>> baris =
        await _client.from('petugas_applications').select();
    return baris.map(_pengajuanDariBaris).toList();
  }

  @override
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  }) async {
    final String fungsi =
        status == PengajuanStatus.disetujui ? 'setujui_pengajuan' : 'tolak_pengajuan';
    await _client.rpc(fungsi, params: {
      'p_id': pengajuanId,
      'p_catatan': catatanAdmin,
    });
  }

  @override
  Future<List<InviteCode>> daftarKodeUndangan() async {
    final List<Map<String, dynamic>> baris =
        await _client.from('invite_codes').select();
    return baris
        .map((Map<String, dynamic> b) => InviteCode(
              kode: b['kode'] as String,
              dibuatOleh: (b['dibuat_oleh'] as String?) ?? '',
              kedaluwarsaPada:
                  DateTime.parse(b['berlaku_sampai'] as String).toLocal(),
              dipakaiOleh: b['dipakai_oleh'] as String?,
              dipakaiPada: b['dipakai_pada'] == null
                  ? null
                  : DateTime.parse(b['dipakai_pada'] as String).toLocal(),
              wilayah: b['wilayah'] as String?,
              kuota: (b['kuota'] as num?)?.toInt() ?? 1,
              terpakai: (b['terpakai'] as num?)?.toInt() ?? 0,
              status: _statusKode(b['status'] as String?),
            ))
        .toList();
  }

  KodeStatus _statusKode(String? teks) => switch (teks) {
        'dicabut' => KodeStatus.dicabut,
        'arsip' => KodeStatus.arsip,
        _ => KodeStatus.aktif,
      };

  @override
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  }) async {
    final String kode = await _client.rpc(
      'buat_kode_undangan',
      params: {
        'p_wilayah': wilayah,
        'p_kuota': kuota,
        'p_berlaku_jam': masaBerlaku.inHours,
      },
    );
    return kode;
  }

  @override
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  }) async {
    await _client
        .from('invite_codes')
        .update({'status': switch (status) {
            KodeStatus.aktif => 'aktif',
            KodeStatus.dicabut => 'dicabut',
            KodeStatus.arsip => 'arsip',
          }})
        .eq('kode', kode);
  }

  @override
  Future<void> hapusKodeUndangan(String kode) async {
    await _client.from('invite_codes').delete().eq('kode', kode);
  }

  @override
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  }) async {
    await _client.rpc(
      'tugaskan_petugas',
      params: {'p_laporan': laporanId, 'p_petugas': petugasId},
    );
  }

  @override
  Future<RingkasanAdmin?> ringkasanAdmin() async {
    final Map<String, dynamic>? baris =
        await _client.from('ringkasan_admin').select().maybeSingle();
    if (baris == null) return null;
    return RingkasanAdmin(
      jumlahPetugas: (baris['jumlah_petugas'] as num?)?.toInt() ?? 0,
      jumlahKontributor: (baris['jumlah_kontributor'] as num?)?.toInt() ?? 0,
      pengajuanMenunggu: (baris['pengajuan_menunggu'] as num?)?.toInt() ?? 0,
    );
  }
}
