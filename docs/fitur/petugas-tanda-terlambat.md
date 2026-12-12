# Tanda Terlambat 48 Jam

- **Task**: T24
- **Status**: Selesai
- **Branch**: `feature/petugas-tanda-terlambat`

## Tujuan

Petugas perlu cepat melihat laporan yang sudah lewat batas 48 jam tanpa
membuka tiap detail satu per satu.

## Alur / Perilaku Baru

- `isOverdue` memakai perbandingan waktu UTC agar hasil sama di semua zona waktu.
- `TerlambatBadge` menampilkan badge "Terlambat" saat umur laporan sudah 48 jam
  dan statusnya belum final (belum `Selesai` atau `Ditolak`).

## Perubahan Backend

Tidak ada. Perhitungan murni di lapisan domain.

## Cara Menguji

1. `flutter test test/features/terlambat_badge_test.dart`
2. `flutter test test/domain/overdue_test.dart`

## Catatan

Badge dibuat reusable supaya bisa dipakai di daftar laporan dan detail laporan.
