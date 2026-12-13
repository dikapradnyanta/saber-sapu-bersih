import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/models.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/features/admin/admin_stats.dart';

Report buatLaporan({
  required String id,
  required ReportStatus status,
  required DateTime dibuatPada,
  DateTime? selesaiPada,
  double lat = -8.69,
  double lon = 115.22,
}) => Report(
      id: id,
      pelaporId: 'warga-1',
      lat: lat,
      lon: lon,
      keterangan: 'Sampah di jalan',
      status: status,
      dibuatPada: dibuatPada,
      selesaiPada: selesaiPada,
    );

void main() {
  final DateTime now = DateTime(2026, 12, 12, 10);

  group('hitungAdminStats', () {
    test('menghitung total, tuntas, diangkut, dan terlambat', () {
      final AdminStats stats = hitungAdminStats(
        laporan: [
          buatLaporan(
            id: '1',
            status: ReportStatus.selesai,
            dibuatPada: now.subtract(const Duration(hours: 10)),
            selesaiPada: now.subtract(const Duration(hours: 8)),
          ),
          buatLaporan(
            id: '2',
            status: ReportStatus.diangkut,
            dibuatPada: now.subtract(const Duration(hours: 2)),
          ),
          buatLaporan(
            id: '3',
            status: ReportStatus.dilaporkan,
            dibuatPada: now.subtract(const Duration(hours: 60)),
          ),
        ],
        sekarang: now,
      );

      expect(stats.total, 3);
      expect(stats.tuntas, 1);
      expect(stats.diakut, 1);
      expect(stats.terlambat, 1);
      expect(stats.perluTindakan, 1);
      expect(stats.persenTuntas, closeTo(33.3, 0.1));
    });

    test('rata-rata respons dihitung dari laporan selesai', () {
      final AdminStats stats = hitungAdminStats(
        laporan: [
          buatLaporan(
            id: '1',
            status: ReportStatus.selesai,
            dibuatPada: now.subtract(const Duration(hours: 4)),
            selesaiPada: now.subtract(const Duration(hours: 2)),
          ),
        ],
        sekarang: now,
      );

      expect(stats.rataRespons, const Duration(hours: 2));
    });

    test('grafik mingguan berisi tujuh hari', () {
      final AdminStats stats = hitungAdminStats(
        laporan: [
          buatLaporan(
            id: '1',
            status: ReportStatus.dilaporkan,
            dibuatPada: DateTime(now.year, now.month, now.day, 8),
          ),
        ],
        sekarang: now,
      );

      expect(stats.laporanPerHari.length, 7);
      expect(stats.labelHari.length, 7);
      expect(stats.laporanPerHari.last, 1);
    });
  });

  group('pemetaan wilayah', () {
    test('titik dipetakan ke kecamatan kasar Kota Denpasar', () {
      expect(boroughDariTitik(-8.71, 115.22), 'Denpasar Selatan');
      expect(boroughDariTitik(-8.60, 115.22), 'Denpasar Utara');
      expect(boroughDariTitik(-8.67, 115.30), 'Denpasar Timur');
      expect(boroughDariTitik(-8.67, 115.20), 'Denpasar Barat');
    });

    test('jumlah laporan per borough terhitung', () {
      final Map<String, int> hasil = laporanPerBorough([
        buatLaporan(
          id: '1',
          status: ReportStatus.dilaporkan,
          dibuatPada: now,
          lat: -8.71,
        ),
        buatLaporan(
          id: '2',
          status: ReportStatus.dilaporkan,
          dibuatPada: now,
          lat: -8.71,
        ),
      ]);

      expect(hasil['Denpasar Selatan'], 2);
      expect(hasil['Denpasar Utara'], 0);
    });
  });
}
