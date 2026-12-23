/// Periode papan peringkat yang bisa dipilih.
enum Periode { mingguan, bulanan, semua }

extension PeriodeLabel on Periode {
  String get label => switch (this) {
        Periode.mingguan => 'Mingguan',
        Periode.bulanan => 'Bulanan',
        Periode.semua => 'Semua',
      };

  /// Teks periode di subjudul kepala.
  String get ringkas => switch (this) {
        Periode.mingguan => 'Minggu Ini',
        Periode.bulanan => 'Bulan ${namaBulan(DateTime.now().month)}',
        Periode.semua => 'Semua Waktu',
      };
}

/// Nama bulan dalam bahasa Indonesia.
String namaBulan(int bulan) => const <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ][bulan - 1];
