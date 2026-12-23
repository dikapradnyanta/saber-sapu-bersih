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

/// Nomor tiket laporan, contoh "#SBR-0003" (fake) atau "#SBR-3F9A2C" (UUID).
String nomorTiket(String id) {
  // Mode fake/demo: "laporan-3" -> #SBR-0003
  if (id.startsWith('laporan-')) {
    final String nomor = id.substring('laporan-'.length);
    return '#SBR-${nomor.padLeft(4, '0')}';
  }

  // Mode Supabase: UUID -> #SBR-3F9A2C
  final String bersih = id.replaceAll('-', '').toUpperCase();
  final String pendek = bersih.length > 6 ? bersih.substring(0, 6) : bersih;
  return '#SBR-$pendek';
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
