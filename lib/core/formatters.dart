/// Format waktu relatif singkat untuk daftar laporan.
String formatWaktuRelatif(DateTime waktu, {DateTime? sekarang}) {
  final DateTime now = sekarang ?? DateTime.now();
  final Duration selisih = now.difference(waktu);

  if (selisih.inMinutes < 1) return 'Baru saja';
  if (selisih.inMinutes < 60) return '${selisih.inMinutes} menit lalu';
  if (selisih.inHours < 24) return '${selisih.inHours} jam lalu';
  if (selisih.inDays == 1) return 'Kemarin';
  if (selisih.inDays < 7) return '${selisih.inDays} hari lalu';
  return '${waktu.day}/${waktu.month}/${waktu.year}';
}

/// Nomor tiket laporan, contoh "#SBR-0482".
String nomorTiket(String id) {
  final String angka = id.replaceAll(RegExp(r'[^0-9]'), '');
  return '#SBR-${angka.padLeft(4, '0')}';
}

/// Nomor pengajuan petugas, contoh "#PJ-0001".
String nomorPengajuan(String id) {
  final String angka = id.replaceAll(RegExp(r'[^0-9]'), '');
  return '#PJ-${angka.padLeft(4, '0')}';
}

/// Format tanggal dan jam singkat, contoh "10 Des, 09:14".
String formatTanggalJam(DateTime waktu) {
  const List<String> bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final String jam = waktu.hour.toString().padLeft(2, '0');
  final String menit = waktu.minute.toString().padLeft(2, '0');
  return '${waktu.day} ${bulan[waktu.month - 1]}, $jam:$menit';
}
