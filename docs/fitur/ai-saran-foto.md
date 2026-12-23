# Saran AI untuk foto laporan

- **Task**: Tahap 6 (AI on-device)
- **Status**: Dikerjakan
- **Branch**: `feature/ui-warga`

## Tujuan

Warga mengambil foto saat membuat laporan. Aplikasi memberi saran otomatis
apakah foto itu menunjuk ke sampah, supaya petugas punya petunjuk awal.
Saran hanya alat bantu: status dan poin tetap ditentukan aturan pasti.

## Alur / Perilaku Baru

1. Di form laporan, warga memotret atau memilih foto.
2. Foto dibaca di HP dengan ML Kit Image Labeling (model dasar bawaan paket,
   tanpa biaya API).
3. Label dengan skor tertinggi dipakai untuk menentukan kesimpulan:
   `ya`, `ragu`, atau `tidak`. Skor di bawah 0,7 hasilnya `ragu`.
4. Kesimpulan disimpan di `ai_label` dan skornya di `ai_skor`, lalu tampil sebagai
   syarat di kotak foto.
5. Kalau ML Kit gagal atau tidak mengembalikan label, kolom AI dibiarkan kosong
   dan laporan tetap dikirim untuk diproses manual.

Aturan kesimpulan ada di `lib/domain/ai_saran.dart` dan sudah diuji. Panggilan
ML Kit ada di `lib/services/ai/deteksi_foto_ai.dart`.

## Perubahan Backend

Tidak ada. Kolom `ai_label` dan `ai_skor` sudah ada di rancangan tabel
`reports` dan sudah didukung `SaberRepository.kirimLaporan`.

## Cara Menguji

1. `flutter test` dan `flutter analyze`.
2. Di emulator Android, buka form laporan, potret tumpukan sampah, dan cek
   baris "Saran AI" muncul di kotak foto.
3. Matikan kamera atau pakai foto buram: laporan tetap bisa dikirim tanpa
   saran AI.

## Catatan

- Daftar kata kunci label sampah masih sementara. Perlu dikalibrasi dengan
  10-15 foto sampel (sampah, bukan sampah, buram) sebelum dipakai serius.
- ML Kit hanya jalan di Android dan iOS, bukan web.
- Saran sudah tampil di panel petugas lewat `AiSaranCard` pada detail laporan
  petugas (T39). Kartu memakai kesimpulan yang sama dengan `lib/domain/ai_saran.dart`,
  jadi tinggal baca `ai_label` dan `ai_skor` dari laporan.
