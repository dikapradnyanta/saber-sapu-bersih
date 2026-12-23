import 'package:saber/domain/invite_code.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models/kode_undangan.dart';
import 'package:saber/models/laporan.dart';
import 'package:saber/models/notifikasi.dart';
import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/profil.dart';
import 'fake_saber_state.dart';

/// Mengisi data contoh untuk mode demo.
///
/// Data ini hanya hidup di memori dan tidak pernah menyentuh backend.
void isiDataDemo(FakeSaberState state) {
  final DateTime now = state.clock();

  state.profiles.addAll(const [
    // `warga-1` adalah akun demo yang dipakai saat masuk, jadi ia
    // sengaja berada di peringkat empat supaya baris "Posisi Kamu" terlihat.
    Profile(
      id: 'warga-1',
      nama: 'Made Putra',
      role: UserRole.warga,
      poin: 120,
      poinMingguan: 120,
      poinBulanan: 120,
    ),
    Profile(
      id: 'warga-2',
      nama: 'Ni Luh Sari',
      role: UserRole.warga,
      poin: 240,
      poinMingguan: 240,
      poinBulanan: 240,
    ),
    Profile(
      id: 'warga-3',
      nama: 'Kadek Wijaya',
      role: UserRole.warga,
      poin: 190,
      poinMingguan: 190,
      poinBulanan: 190,
    ),
    Profile(
      id: 'warga-4',
      nama: 'Putu Mahendra',
      role: UserRole.warga,
      poin: 150,
      poinMingguan: 150,
      poinBulanan: 150,
    ),
    Profile(
      id: 'warga-5',
      nama: 'Komang Ayu',
      role: UserRole.warga,
      poin: 90,
      poinMingguan: 90,
      poinBulanan: 90,
    ),
    Profile(
      id: 'warga-6',
      nama: 'Gede Pratama',
      role: UserRole.warga,
      poin: 70,
      poinMingguan: 70,
      poinBulanan: 70,
    ),
    Profile(id: 'petugas-1', nama: 'Made Wirawan', role: UserRole.petugas),
  ]);

  // Satu kode undangan yang masih berlaku dan satu yang sudah kedaluwarsa.
  state.kodeUndangan.addAll([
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

  state.notifikasi.add(
    Notifikasi(
      id: 'notif-pengajuan-demo',
      userId: 'warga-1',
      judul: 'Pengajuan sebagai petugas',
      pesan: 'Status pengajuanmu: Menunggu',
      waktu: now.subtract(const Duration(hours: 6)),
      jenis: NotifikasiJenis.petugas,
    ),
  );

  state.notifikasi.addAll([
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

  state.pengajuan.add(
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

  state.reports.addAll([
    Report(
      id: 'laporan-${state.nomorLaporan++}',
      pelaporId: 'warga-1',
      lat: -8.6777,
      lon: 115.2336,
      keterangan: 'Tumpukan kardus di dekat potensi listrik, menutupi trotoar.',
      alamat: 'Jl. Tukad Yeh Aya',
      jenisSampah: 'Rumah Tangga',
      status: ReportStatus.dilaporkan,
      dibuatPada: now.subtract(const Duration(hours: 3)),
    ),
    Report(
      id: 'laporan-${state.nomorLaporan++}',
      pelaporId: 'warga-2',
      lat: -8.6795,
      lon: 115.2066,
      keterangan: 'Botol plastik berserakan di sepanjang saluran air.',
      alamat: 'Jl. Pulau Kawe',
      jenisSampah: 'Plastik & Kemasan',
      status: ReportStatus.diverifikasi,
      dibuatPada: now.subtract(const Duration(hours: 20)),
    ),
    Report(
      id: 'laporan-${state.nomorLaporan++}',
      pelaporId: 'warga-1',
      lat: -8.6950,
      lon: 115.2188,
      keterangan: 'Sampah rumah tangga menumpuk di lahan kosong.',
      alamat: 'Jl. Raya Sesetan',
      jenisSampah: 'Rumah Tangga',
      status: ReportStatus.selesai,
      dibuatPada: now.subtract(const Duration(days: 4)),
      selesaiPada: now.subtract(const Duration(days: 3)),
    ),
    Report(
      id: 'laporan-${state.nomorLaporan++}',
      pelaporId: 'warga-1',
      lat: -8.6817,
      lon: 115.1933,
      keterangan: 'Puing bangunan bercampur dengan tavut.',
      alamat: 'Jl. Teuku Umar Barat',
      jenisSampah: 'Puing Bangunan',
      status: ReportStatus.selesai,
      dibuatPada: now.subtract(const Duration(days: 8)),
      selesaiPada: now.subtract(const Duration(days: 7)),
    ),
  ]);
}
