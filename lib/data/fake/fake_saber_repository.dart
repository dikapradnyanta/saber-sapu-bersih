import '../../core/formatters.dart';
import '../../domain/duplicate.dart';
import '../../domain/invite_code.dart';
import '../../domain/points.dart';
import '../../domain/report_status.dart';
import '../models.dart';
import '../repositories.dart';

/// Implementasi in-memory [SaberRepository].
///
/// Data hanya hidup di memori: tidak pernah dikirim ke Supabase dan tidak
/// pernah ditulis ke berkas SQL. Dipakai selama backend belum tersedia dan
/// untuk menjalankan aplikasi dalam mode demo.
class FakeSaberRepository implements SaberRepository {
  FakeSaberRepository({
    bool demo = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (demo) _isiDataDemo();
  }

  final DateTime Function() _clock;

  final List<Profile> _profiles = [];
  final List<Report> _reports = [];
  final List<ReportStatusLog> _logs = [];
  final List<PetugasApplication> _pengajuan = [];
  final List<InviteCode> _kodeUndangan = [];
  final List<Notifikasi> _notifikasi = [];
  int _counter = 0;

  /// Akun yang sedang masuk, null kalau belum login.
  Profile? _pengguna;

  /// Nomor urut laporan, dipakai sebagai nomor tiket (#SBR-0482).
  int _nomorLaporan = 482;

  String _id(String prefix) => '$prefix-${++_counter}';

  @override
  Future<List<Profile>> daftarProfil() async => List.unmodifiable(_profiles);

  @override
  Future<Profile?> profil(String id) async {
    for (final Profile p in _profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Report>> daftarLaporan() async => List.unmodifiable(_reports);

  @override
  Future<List<Report>> laporanSaya(String pelaporId) async => List.unmodifiable(
    _reports.where((Report r) => r.pelaporId == pelaporId),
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
    final DateTime now = _clock();

    final DuplicateMatch? duplikat = findDuplicate(
      calon: LokasiLaporan(lat: lat, lon: lon, dibuatPada: now),
      existing: _reports.map(
        (Report r) => LokasiLaporan(lat: r.lat, lon: r.lon, dibuatPada: r.dibuatPada),
      ),
      now: now,
    );
    if (duplikat != null) {
      throw DuplicateReportException(distanceMeters: duplikat.distanceMeters);
    }

    final Report laporan = Report(
      id: 'laporan-${_nomorLaporan++}',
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
    _reports.add(laporan);
    return laporan;
  }

  @override
  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
  }) async {
    final int index = _reports.indexWhere((Report r) => r.id == laporanId);
    if (index < 0) {
      throw StateError('Laporan $laporanId tidak ditemukan');
    }

    final Report lama = _reports[index];
    if (!canTransition(lama.status, status)) {
      throw InvalidStatusTransitionException(dari: lama.status, ke: status);
    }

    final DateTime now = _clock();
    final Report baru = lama.copyWith(
      status: status,
      selesaiPada: status == ReportStatus.selesai ? now : lama.selesaiPada,
    );
    _reports[index] = baru;

    final ReportStatusLog log = ReportStatusLog(
      id: _id('log'),
      laporanId: laporanId,
      dariStatus: lama.status,
      keStatus: status,
      oleh: lama.pelaporId,
      waktu: now,
    );
    _logs.add(log);

    _notifikasi.add(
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
      final int profilIndex = _profiles.indexWhere(
        (Profile p) => p.id == lama.pelaporId,
      );
      if (profilIndex >= 0) {
        final Profile p = _profiles[profilIndex];
        _profiles[profilIndex] = p.copyWith(poin: p.poin + poin);
      }
    }

    return baru;
  }

  @override
  Future<List<ReportStatusLog>> statusLog(String laporanId) async =>
      List.unmodifiable(_logs.where((ReportStatusLog l) => l.laporanId == laporanId));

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
    final PetugasApplication pengajuan = PetugasApplication(
      id: 'pengajuan-${++_counter}',
      userId: userId,
      namaLengkap: namaLengkap,
      instansi: instansi,
      noHp: noHp,
      noIdentitas: noIdentitas,
      alasan: alasan,
      status: PengajuanStatus.menunggu,
      dibuatPada: _clock(),
      dokumenUrl: dokumenUrl,
    );
    _pengajuan.add(pengajuan);
    _notifikasi.add(
      Notifikasi(
        id: 'notif-pengajuan-${pengajuan.id}',
        userId: userId,
        judul: 'Pengajuan sebagai petugas',
        pesan: 'Status pengajuanmu: ${pengajuanStatusLabels[pengajuan.status]!}',
        waktu: pengajuan.dibuatPada,
        jenis: NotifikasiJenis.petugas,
      ),
    );
    return pengajuan;
  }

  @override
  Future<PetugasApplication?> pengajuanPetugas(String userId) async {
    final List<PetugasApplication> milik = _pengajuan
        .where((PetugasApplication p) => p.userId == userId)
        .toList()
      ..sort((PetugasApplication a, PetugasApplication b) =>
          b.dibuatPada.compareTo(a.dibuatPada));
    return milik.isEmpty ? null : milik.first;
  }

  @override
  Future<bool> pakaiKodeUndangan({
    required String kode,
    required String userId,
  }) async {
    final String kunci = kode.trim().toUpperCase();
    final int index = _kodeUndangan.indexWhere((InviteCode k) => k.kode == kunci);
    if (index < 0) return false;

    final InviteCode kodeUndangan = _kodeUndangan[index];
    if (!kodeUndangan.bisaDipakai(_clock())) {
      return false;
    }

    _kodeUndangan[index] = kodeUndangan.copyWith(
      dipakaiOleh: kodeUndangan.dipakaiOleh ?? userId,
      dipakaiPada: kodeUndangan.dipakaiPada ?? _clock(),
      terpakai: kodeUndangan.terpakai + 1,
    );

    // Peran diubah server, jadi perubahan di sini meniru efek fungsi database.
    final int profilIndex = _profiles.indexWhere((Profile p) => p.id == userId);
    if (profilIndex >= 0) {
      _profiles[profilIndex] =
          _profiles[profilIndex].copyWith(role: UserRole.petugas);
    }
    return true;
  }

  @override
  Future<List<Notifikasi>> daftarNotifikasi(String userId) async {
    final List<Notifikasi> hasil = _notifikasi
        .where((Notifikasi n) => n.userId == userId)
        .toList();

    hasil.sort((Notifikasi a, Notifikasi b) => b.waktu.compareTo(a.waktu));
    return List.unmodifiable(hasil);
  }

  @override
  Future<void> tandaiNotifikasiDibaca(String userId) async {
    for (int i = 0; i < _notifikasi.length; i++) {
      if (_notifikasi[i].userId == userId) {
        _notifikasi[i] = _notifikasi[i].copyWith(dibaca: true);
      }
    }
  }

  @override
  Profile? get penggunaSaatIni => _pengguna;

  @override
  Future<Profile> masuk({required String email, required String sandi}) async {
    if (email.trim().isEmpty || sandi.isEmpty) {
      throw const AuthException('Email dan kata sandi wajib diisi');
    }
    // Peran ditentukan dari-awalan email supaya mode demo bisa mencoba
    // semua peran tanpa server: petugas@..., admin@..., selain itu warga.
    final String nama = email.split('@').first;
    final UserRole role = email.startsWith('admin')
        ? UserRole.admin
        : email.startsWith('petugas')
            ? UserRole.petugas
            : UserRole.warga;
    _pengguna = Profile(id: '$nama-1', nama: nama, role: role);
    return _pengguna!;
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
    _pengguna = Profile(id: _id('warga'), nama: nama.trim(), role: UserRole.warga);
    return _pengguna!;
  }

  @override
  Future<void> keluar() async {
    _pengguna = null;
  }

  @override
  Future<List<PetugasApplication>> daftarPengajuanPetugas() async =>
      List.unmodifiable(_pengajuan);

  @override
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  }) async {
    final int index = _pengajuan.indexWhere(
      (PetugasApplication p) => p.id == pengajuanId,
    );
    if (index < 0) {
      throw StateError('Pengajuan $pengajuanId tidak ditemukan');
    }
    final PetugasApplication lama = _pengajuan[index];
    if (lama.status != PengajuanStatus.menunggu) {
      throw StateError('Pengajuan sudah diproses');
    }

    final DateTime now = _clock();
    _pengajuan[index] = PetugasApplication(
      id: lama.id,
      userId: lama.userId,
      namaLengkap: lama.namaLengkap,
      instansi: lama.instansi,
      noHp: lama.noHp,
      noIdentitas: lama.noIdentitas,
      alasan: lama.alasan,
      status: status,
      dibuatPada: lama.dibuatPada,
      dokumenUrl: lama.dokumenUrl,
      catatanAdmin: catatanAdmin,
      diprosesOleh: _pengguna?.id,
      diprosesPada: now,
    );

    if (status == PengajuanStatus.disetujui) {
      final int profilIndex =
          _profiles.indexWhere((Profile p) => p.id == lama.userId);
      if (profilIndex >= 0 &&
          _profiles[profilIndex].role == UserRole.warga) {
        _profiles[profilIndex] =
            _profiles[profilIndex].copyWith(role: UserRole.petugas);
      }
    }
  }

  @override
  Future<List<InviteCode>> daftarKodeUndangan() async =>
      List.unmodifiable(_kodeUndangan);

  @override
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  }) async {
    final String kode =
        'SB${DateTime.now().microsecondsSinceEpoch.toString().substring(4)}';
    _kodeUndangan.add(
      InviteCode(
        kode: kode,
        dibuatOleh: _pengguna?.id ?? 'admin-1',
        kedaluwarsaPada: _clock().add(masaBerlaku),
        wilayah: wilayah,
        kuota: kuota < 1 ? 1 : kuota,
      ),
    );
    return kode;
  }

  @override
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  }) async {
    final int index = _kodeUndangan.indexWhere((InviteCode k) => k.kode == kode);
    if (index < 0) return;
    _kodeUndangan[index] = _kodeUndangan[index].copyWith(status: status);
  }

  @override
  Future<void> hapusKodeUndangan(String kode) async {
    _kodeUndangan.removeWhere((InviteCode k) => k.kode == kode);
  }

  @override
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  }) async {
    final int index = _reports.indexWhere((Report r) => r.id == laporanId);
    if (index < 0) return;
    _reports[index] = _reports[index].copyWith(petugasId: petugasId);
  }

  @override
  Future<RingkasanAdmin?> ringkasanAdmin() async {
    if (_pengguna?.role != UserRole.admin) return null;
    return RingkasanAdmin(
      jumlahPetugas:
          _profiles.where((Profile p) => p.role == UserRole.petugas).length,
      jumlahKontributor:
          _reports.map((Report r) => r.pelaporId).toSet().length,
      pengajuanMenunggu: _pengajuan
          .where((PetugasApplication p) => p.status == PengajuanStatus.menunggu)
          .length,
    );
  }

  /// Data contoh untuk mode demo. Tidak pernah menyentuh backend.
  void _isiDataDemo() {
    final DateTime now = _clock();

    _profiles.addAll(const [
      Profile(id: 'warga-1', nama: 'Putu Ayu', role: UserRole.warga, poin: 20),
      Profile(id: 'warga-2', nama: 'Ni Ketut', role: UserRole.warga, poin: 10),
      Profile(id: 'petugas-1', nama: 'Made Wirawan', role: UserRole.petugas),
    ]);

    // Satu kode undangan yang masih berlaku dan satu yang sudah kedaluwarsa.
    _kodeUndangan.addAll([
      InviteCode(
        kode: 'SB2026',
        dibuatOleh: 'admin-1',
        kedaluwarsaPada: now.add(masaBerlakuKodeUndangan),
      ),
      InviteCode(
        kode: 'SB2025',
        dibuatOleh: 'admin-1',
        kedaluwarsaPada: now.subtract(const Duration(days: 1)),
      ),
    ]);

    _notifikasi.add(
      Notifikasi(
        id: 'notif-pengajuan-demo',
        userId: 'warga-1',
        judul: 'Pengajuan sebagai petugas',
        pesan: 'Status pengajuanmu: Menunggu',
        waktu: now.subtract(const Duration(hours: 6)),
        jenis: NotifikasiJenis.petugas,
      ),
    );

    _notifikasi.addAll([
      Notifikasi(
        id: 'notif-demo-1',
        userId: 'warga-1',
        judul: 'Laporan #SBR-0479 selesai',
        pesan:
            'Jl. Gatot Subroto Timur sudah dibersihkan petugas. '
            'Kamu mendapat +10 poin.',
        waktu: now.subtract(const Duration(minutes: 14)),
        jenis: NotifikasiJenis.poin,
        badge: '+10 poin',
      ),
      Notifikasi(
        id: 'notif-demo-2',
        userId: 'warga-1',
        judul: 'Armada menuju Jl. Tukad Yeh Aya',
        pesan:
            'Petugas sedang dalam perjalanan mengangkut laporan #SBR-0483.',
        waktu: now.subtract(const Duration(hours: 1)),
        jenis: NotifikasiJenis.laporan,
      ),
      Notifikasi(
        id: 'notif-demo-3',
        userId: 'warga-1',
        judul: 'Laporan di Gang Melati diverifikasi',
        pesan:
            'Petugas Wayan Sari mengonfirmasi titik sampah dan menjadwalkan '
            'pengangkutan.',
        waktu: now.subtract(const Duration(days: 1, minutes: 20)),
        jenis: NotifikasiJenis.laporan,
      ),
      Notifikasi(
        id: 'notif-demo-4',
        userId: 'warga-1',
        judul: 'Peringkat #4 di Denpasar Selatan',
        pesan:
            'Total 140 poin terkumpul minggu ini dari 14 laporan terverifikasi.',
        waktu: now.subtract(const Duration(days: 2)),
        jenis: NotifikasiJenis.peringkat,
      ),
    ]);

    _pengajuan.add(
      PetugasApplication(
        id: 'pengajuan-demo',
        userId: 'warga-1',
        namaLengkap: 'Putu Ayu',
        instansi: 'Dinas Kebersihan dan Pertamanan',
        noHp: '081234567890',
        noIdentitas: '1234567890',
        alasan: 'Terdaftar sebagai petugas lapangan sejak tahun lalu.',
        status: PengajuanStatus.menunggu,
        dibuatPada: now.subtract(const Duration(hours: 6)),
      ),
    );

    _reports.addAll([
      Report(
        id: 'laporan-${_nomorLaporan++}',
        pelaporId: 'warga-1',
        lat: -8.6500,
        lon: 115.2200,
        keterangan: 'Tumpukan kardus di dekat potensi listrik, menutupi trotoar.',
        alamat: 'Jl. Tukad Yeh Aya',
        jenisSampah: 'Rumah Tangga',
        status: ReportStatus.dilaporkan,
        dibuatPada: now.subtract(const Duration(hours: 3)),
      ),
      Report(
        id: 'laporan-${_nomorLaporan++}',
        pelaporId: 'warga-2',
        lat: -8.6530,
        lon: 115.2260,
        keterangan: 'Botol plastik berserakan di sepanjang saluran air.',
        alamat: 'Jl. Pulau Kawe',
        jenisSampah: 'Plastik & Kemasan',
        status: ReportStatus.diverifikasi,
        dibuatPada: now.subtract(const Duration(hours: 20)),
      ),
      Report(
        id: 'laporan-${_nomorLaporan++}',
        pelaporId: 'warga-1',
        lat: -8.6580,
        lon: 115.2130,
        keterangan: 'Sampah rumah tangga menumpuk di lahan kosong.',
        alamat: 'Jl. Raya Sesetan',
        jenisSampah: 'Rumah Tangga',
        status: ReportStatus.selesai,
        dibuatPada: now.subtract(const Duration(days: 4)),
        selesaiPada: now.subtract(const Duration(days: 3)),
      ),
      Report(
        id: 'laporan-${_nomorLaporan++}',
        pelaporId: 'warga-1',
        lat: -8.6601,
        lon: 115.2105,
        keterangan: 'Puing bangunan bercampur dengan tavut.',
        alamat: 'Jl. Teuku Umar Barat',
        jenisSampah: 'Puing Bangunan',
        status: ReportStatus.selesai,
        dibuatPada: now.subtract(const Duration(days: 8)),
        selesaiPada: now.subtract(const Duration(days: 7)),
      ),
    ]);
  }
}
