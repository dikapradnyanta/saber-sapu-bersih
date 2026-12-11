import '../../domain/duplicate.dart';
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
  int _counter = 0;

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
  Future<Report> ubahStatus(String laporanId, ReportStatus status) async {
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

    _logs.add(
      ReportStatusLog(
        id: _id('log'),
        laporanId: laporanId,
        dariStatus: lama.status,
        keStatus: status,
        oleh: lama.pelaporId,
        waktu: now,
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

  /// Data contoh untuk mode demo. Tidak pernah menyentuh backend.
  void _isiDataDemo() {
    final DateTime now = _clock();

    _profiles.addAll(const [
      Profile(id: 'warga-1', nama: 'Putu Ayu', role: UserRole.warga, poin: 20),
      Profile(id: 'warga-2', nama: 'Ni Ketut', role: UserRole.warga, poin: 10),
      Profile(id: 'petugas-1', nama: 'Made Wirawan', role: UserRole.petugas),
    ]);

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
