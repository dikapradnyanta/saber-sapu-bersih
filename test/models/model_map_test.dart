import 'package:flutter_test/flutter_test.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  group('Model toMap dan fromMap', () {
    test('laporan kembali sama setelah disimpan dan dibaca', () {
      final Report laporan = Report(
        id: 'laporan-1',
        pelaporId: 'warga-1',
        lat: -8.67,
        lon: 115.21,
        keterangan: 'Tumpukan kardus',
        status: ReportStatus.diverifikasi,
        dibuatPada: DateTime(2026, 12, 10, 9, 30),
        alamat: 'Jl. Tukad Yeh Aya',
        jenisSampah: 'Rumah Tangga',
        fotoUrl: 'https://contoh/foto.jpg',
        selesaiPada: DateTime(2026, 12, 11, 10),
        aiLabel: 'trash',
        aiSkor: 0.82,
        petugasId: 'petugas-1',
      );

      final Report kembali = Report.fromMap(laporan.toMap());

      expect(kembali.id, laporan.id);
      expect(kembali.pelaporId, laporan.pelaporId);
      expect(kembali.lat, laporan.lat);
      expect(kembali.lon, laporan.lon);
      expect(kembali.keterangan, laporan.keterangan);
      expect(kembali.status, laporan.status);
      expect(kembali.dibuatPada, laporan.dibuatPada);
      expect(kembali.alamat, laporan.alamat);
      expect(kembali.jenisSampah, laporan.jenisSampah);
      expect(kembali.fotoUrl, laporan.fotoUrl);
      expect(kembali.selesaiPada, laporan.selesaiPada);
      expect(kembali.aiLabel, laporan.aiLabel);
      expect(kembali.aiSkor, laporan.aiSkor);
      expect(kembali.petugasId, laporan.petugasId);
    });

    test('status dan waktu rusak dibaca dengan nilai aman', () {
      final Report laporan = Report.fromMap(<String, dynamic>{
        'id': 'laporan-2',
        'pelapor_id': 'warga-2',
        'lat': 0,
        'lon': 0,
        'keterangan': '',
        'status': 'entah',
        'dibuat_pada': 'bukan tanggal',
      });

      expect(laporan.status, ReportStatus.dilaporkan);
      expect(laporan.selesaiPada, isNull);
    });

    test('profil kembali sama setelah disimpan dan dibaca', () {
      final Profile profil = Profile(
        id: 'warga-1',
        nama: 'Made Putra',
        role: UserRole.petugas,
        poin: 120,
        poinMingguan: 30,
        poinBulanan: 90,
      );

      final Profile kembali = Profile.fromMap(profil.toMap());

      expect(kembali.id, profil.id);
      expect(kembali.nama, profil.nama);
      expect(kembali.role, UserRole.petugas);
      expect(kembali.poin, 120);
      expect(kembali.poinMingguan, 30);
      expect(kembali.poinBulanan, 90);
    });

    test('notifikasi, pengajuan, kode, dan log bisa dibaca dari peta', () {
      final Notifikasi notifikasi = Notifikasi(
        id: 'notif-1',
        userId: 'warga-1',
        judul: 'Laporan selesai',
        pesan: 'Kamu mendapat +10 poin',
        waktu: DateTime(2026, 12, 10, 8),
        jenis: NotifikasiJenis.poin,
        badge: '+10 poin',
      );
      final PetugasApplication pengajuan = PetugasApplication(
        id: 'pengajuan-1',
        userId: 'warga-1',
        namaLengkap: 'Putu Ayu',
        instansi: 'Dinas Kebersihan',
        noHp: '0812',
        noIdentitas: '123',
        alasan: 'Sudah jadi petugas lapangan',
        status: PengajuanStatus.disetujui,
        dibuatPada: DateTime(2026, 12, 9, 7),
      );
      final InviteCode kode = InviteCode(
        kode: 'SB2026',
        dibuatOleh: 'admin-1',
        kedaluwarsaPada: DateTime(2026, 12, 20),
        wilayah: 'Denpasar Selatan',
        kuota: 2,
      );
      final ReportStatusLog log = ReportStatusLog(
        id: 'log-1',
        laporanId: 'laporan-1',
        dariStatus: ReportStatus.dilaporkan,
        keStatus: ReportStatus.diverifikasi,
        oleh: 'petugas-1',
        waktu: DateTime(2026, 12, 10, 9),
      );

      expect(Notifikasi.fromMap(notifikasi.toMap()).badge, '+10 poin');
      expect(Notifikasi.fromMap(notifikasi.toMap()).jenis, NotifikasiJenis.poin);
      expect(
        PetugasApplication.fromMap(pengajuan.toMap()).status,
        PengajuanStatus.disetujui,
      );
      expect(InviteCode.fromMap(kode.toMap()).sisaKuota, 2);
      expect(
        ReportStatusLog.fromMap(log.toMap()).keStatus,
        ReportStatus.diverifikasi,
      );
    });
  });
}
