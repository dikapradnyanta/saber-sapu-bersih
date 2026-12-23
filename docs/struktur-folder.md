# Struktur folder

Setiap folder punya satu tugas. File di dalamnya kecil dan fokus satu hal,
supaya mudah dibaca dan diubah oleh manusia.

| Folder | Isi | Aturan |
| :---- | :---- | :---- |
| `lib/models/` | Data utama: `Report`, `Profile`, `Notifikasi`, `PetugasApplication`, `InviteCode`, `RingkasanAdmin` | Model tidak boleh tahu bentuk layar atau sumber data. Tiap model punya `toMap()` dan `fromMap()` supaya bisa disimpan dan dibaca lagi. |
| `lib/services/` | Akses data dan layanan: repository per domain, implementasi Supabase dan in-memory, layanan lokasi, penyimpanan lokal | Semua baca/tulis data lewat repository. Layar tidak pernah memanggil Supabase langsung. |
| `lib/domain/` | Aturan bisnis murni Dart: status laporan, duplikat, jarak, poin, kode undangan, Terlambat | Tidak boleh mengimport `package:flutter`. Semua aturan di sini wajib ada unit test-nya. |
| `lib/screens/` | Layar aplikasi, dikelompokkan per peran (`warga`, `petugas`, `admin`) | Satu file = satu layar. Widget kecil milik layar disimpan di `widgets/` di sebelahnya. |
| `lib/widgets/` | Widget bersama: tombol, header, badge, gelombang, dan lain-lain | Dipakai lintas layar. Jangan taruh widget khusus satu layar di sini. |
| `lib/state/` | State management (`provider`): `SaberState` | Menyimpan data yang dipakai beberapa layar sekaligus, supaya tidak diunduh berulang. |
| `lib/core/` | Tema, format tanggal, gaya status, konfigurasi runtime, rute | Tidak boleh berisi logika fitur. |

## Aliran data

```
layar (lib/screens) -> state (lib/state) -> repository (lib/services) -> model (lib/models)
                                                        |
                                                        +-> aturan (lib/domain)
```

## Penyimpanan di perangkat

`lib/services/local/penyimpanan_lokal.dart` menyimpan laporan ke
`shared_preferences` (JSON). Laporan yang sudah dikirim tetap ada setelah
aplikasi ditutup dan dibuka lagi. `shared_preferences` dipakai karena isinya
kecil; kalau data tumbuh jadi besar, ganti ke `sqflite` tanpa mengubah
antarmuka `PenyimpananLokal`.

## Aturan pemeliharaan

- Tiap file satu tujuan. Kalau sebuah file mulai besar, pindahkan bagiannya ke
  file baru di folder yang sama dan biarkan file lama sebagai pintu masuk
  (`export` saja) supaya pemanggil tidak berubah.
- Jangan mengubah perilaku saat memecah file. Pindahkan kode apa adanya,
  termasuk komentar.
- `flutter analyze` harus bersih dan `flutter test` harus hijau sebelum PR.
