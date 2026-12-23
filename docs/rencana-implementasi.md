# **Rencana Implementasi Lapor Sampah Liar**

Dec 1, 2026 · @dika

Aplikasi Flutter dengan backend Supabase, dikerjakan tiga orang dalam dua minggu (1–15 Desember 2026). Aturan bisnis ditulis sebagai kode Dart murni yang dites otomatis, lalu diulang di database; fitur AI berjalan di HP tanpa biaya.

## **Identitas aplikasi**

Nama aplikasi **Saber**, singkatan dari Sapu Bersih, dengan jargon "Keburu diangkat Saber".

| Unsur | Pilihan | Catatan |
| :---- | :---- | :---- |
| Nama | Saber | Singkatan dari Sapu Bersih; tidak ada kaitan dengan Satgas Saber Pungli, jelaskan bila ditanya |
| Tagline | Sapu Bersih Sampah Liar | Untuk halaman depan, README, dan deskripsi aplikasi |
| Jargon | Keburu diangkat Saber | Usulan kelompok. Status resmi di aplikasi adalah Diangkut; alternatif yang konsisten: "Lapor dulu, keburu diangkut Saber" |
| ID paket | com.kelompok4.saber | Tentukan sejak awal karena mengubahnya di tengah jalan merepotkan |

* ☐ Cek apakah nama Saber bentrok dengan aplikasi lain di Play Store  
* ☐ Putuskan jargon final: "diangkat" (permainan kata) atau "diangkut" (sesuai status)  
* ☐ Ganti nama paket Dart dari lapor\_sampah\_liar menjadi saber setelah nama final

## **Arsitektur dan stack**

Satu aplikasi Flutter melayani tiga peran (warga, petugas, dan admin), data disimpan di Supabase, dan semua aturan bisnis hidup di kode Dart murni yang mudah dites.

| Komponen | Pilihan | Fungsi |
| :---- | :---- | :---- |
| Aplikasi | Flutter, satu app HP dengan peran warga dan petugas | Layar warga dan petugas, tampilan menurut peran login |
| Backend | Supabase (Auth, Postgres, Storage) | Akun, data laporan, foto |
| Peta | flutter\_map \+ OpenStreetMap | Peta titik laporan di panel petugas, gratis tanpa API key |
| Lokasi dan foto | geolocator, image\_picker | GPS dan foto pada form laporan |
| AI | google\_mlkit\_image\_labeling | Saran verifikasi foto di HP, gratis dan offline |
| Aturan bisnis | lib/domain (Dart murni) | Haversine, status, duplikat, Terlambat, poin; sudah ditulis dengan unit test |
| Admin web | Flutter Web, kode yang sama dengan aplikasi HP | Ringkasan jumlah petugas dan kontributor, persetujuan pengajuan petugas, kode undangan |

Struktur folder: lib/models (data), lib/services (akses data dan layanan), lib/domain (aturan), lib/screens (layar), lib/widgets (widget bersama), lib/state (state management), lib/core (tema dan format).

## **Onboarding, peran, dan admin web**

Pengguna memilih peran saat onboarding. Peran petugas harus diverifikasi lebih dulu, dan admin memantau jumlah petugas dan kontributor lewat website.

1. Layar onboarding menjelaskan fitur Saber, lalu pengguna memilih **Warga** atau **Petugas**.  
2. Warga: daftar atau login, langsung bisa melapor.  
3. Petugas: dua jalur, yaitu **kode undangan** (peran aktif bila kode valid, belum kedaluwarsa, dan belum dipakai) atau **Ajukan formulir sebagai petugas**.  
4. Formulir berisi nama lengkap, instansi atau unit kerja, nomor HP, nomor identitas pegawai, foto surat tugas atau kartu identitas, dan alasan. Status pengajuan: Menunggu, Disetujui, atau Ditolak (dengan catatan admin).  
5. Selama menunggu, akun tetap berperan warga dan aplikasi menampilkan layar "Pengajuan sedang diverifikasi". Begitu admin memutuskan, pengguna diberi tahu di dalam aplikasi lewat langganan realtime Supabase. Notifikasi push (FCM) opsional, hanya bila waktu cukup.  
6. Peran hanya diubah oleh fungsi database di server, tidak pernah oleh aplikasi.

Admin web dibuat dengan Flutter Web dari kode yang sama (satu repo). Hanya akun berperan admin yang bisa masuk, dan akun admin dibuat manual di dashboard Supabase.

| Halaman admin | Isi |
| :---- | :---- |
| Ringkasan | Kartu jumlah petugas, jumlah kontributor, dan pengajuan yang menunggu verifikasi |
| Pengajuan petugas | Daftar pengajuan, lihat data dan foto dokumen, setujui atau tolak dengan catatan |
| Kode undangan | Buat kode sekali pakai dengan masa berlaku, lihat status pemakaian |

Jumlah petugas dihitung dari profil berperan petugas. Kontributor diusulkan sebagai warga yang pernah membuat minimal satu laporan (lihat pertanyaan terbuka). Angkanya diambil dari satu view database ringkasan\_admin yang hanya bisa dibaca admin.

Usulan pembagian: Dhalem mengerjakan tabel, fungsi persetujuan, dan view ringkasan; Dika mengerjakan onboarding dan formulir pengajuan; Krysna mengerjakan halaman admin web.

## **Pembagian tugas**

Usulan awal, silakan disesuaikan di antara kalian bertiga.

| Anggota | Fokus | Hasil |
| :---- | :---- | :---- |
| Dewa Gede Dhalem Keshananda | Backend: skema Supabase, Auth dan peran, aturan duplikat dan poin di database | Migrasi SQL, kebijakan akses per peran |
| I Komang Dika Pradnyanta | Sisi warga: form laporan (foto, GPS, keterangan), riwayat laporan, fitur AI | Layar warga dan saran AI |
| I Gusti Krysna Devananda | Sisi petugas: daftar, verifikasi, ubah status, peta, peringkat | Layar petugas dan papan peringkat |

Bersama: logika domain Dart dan tesnya, README, skenario demo.

## **Jadwal dua minggu**

Tahap 3 dan 4 bisa berjalan paralel setelah tahap 2 selesai. Bagian inti (tahap 1 sampai 5b) selesai lebih dulu; AI dikerjakan sesudahnya.

| Tahap | Tanggal | Isi | Selesai bila |
| :---- | :---- | :---- | :---- |
| 1\. Domain | 1 Des | Haversine, status, duplikat, Terlambat, poin, unit test | flutter test lulus di semua laptop |
| 2\. Supabase | 2–3 Des | Skema, Auth, peran, bucket foto, kebijakan akses | Akun warga dan petugas bisa login dan hanya melihat data sesuai peran |
| 3\. Laporan warga | 3–6 Des | Form foto, GPS, keterangan; tolak duplikat | Laporan masuk ke database, duplikat ditolak dengan pesan jelas |
| 4\. Panel petugas | 3–9 Des | Daftar, verifikasi atau tolak, ubah status, peta, tanda Terlambat | Loncat status ditolak, peta menampilkan titik laporan |
| 5\. Poin dan peringkat | 9–10 Des | \+10 poin saat Selesai, papan peringkat | Poin bertambah sekali per laporan Selesai |
| 5b. Peran dan admin web | 9–12 Des | Onboarding pilih peran, kode undangan, formulir pengajuan, admin web (ringkasan, persetujuan, kode) | Pengajuan disetujui mengubah peran dan pengguna diberi tahu di app; ringkasan menampilkan jumlah petugas dan kontributor |
| 6\. AI | 10–12 Des | ML Kit di HP, saran di panel petugas | Saran muncul, aplikasi tetap jalan jika AI gagal |
| 7\. Penutup | 12–15 Des | Uji menyeluruh, perbaikan, README, latihan demo | Tiga contoh uji lulus di unit test dan di aplikasi |

## **Skema data Supabase**

Lima tabel cukup untuk semua modul. Status Terlambat tidak disimpan; dihitung dari dibuat\_pada.

| Tabel | Kolom utama | Catatan |
| :---- | :---- | :---- |
| profiles | id (= id akun), nama, peran (warga, petugas, atau admin), poin | Poin hanya diubah oleh trigger database |
| reports | id, pelapor\_id, foto\_url, lat, lon, keterangan, status, dibuat\_pada, selesai\_pada, ai\_label, ai\_skor | ai\_label dan ai\_skor boleh kosong |
| report\_status\_log | id, laporan\_id, dari\_status, ke\_status, oleh, waktu | Riwayat perubahan, berguna untuk demo dan audit |
| petugas\_applications | id, user\_id, nama\_lengkap, instansi, no\_hp, no\_identitas, dokumen\_url, alasan, status (menunggu, disetujui, ditolak), catatan\_admin, dibuat\_pada, diproses\_oleh, diproses\_pada | Pengguna hanya melihat pengajuannya sendiri; hanya admin yang mengubah status |
| invite\_codes | kode, dibuat\_oleh, dipakai\_oleh, kedaluwarsa\_pada, dipakai\_pada | Sekali pakai; dicek dan dipakai lewat fungsi database, bukan dari aplikasi |

Foto disimpan di bucket Storage laporan. Warga hanya boleh menambah laporan dan membaca laporannya sendiri; petugas boleh membaca semua laporan dan mengubah status.

## **Aturan bisnis dan cara menegakkannya**

Kode Dart memberi respons cepat di layar; database menjadi penjaga terakhir supaya aturan tidak bisa dilewati.

| Aturan | Di Dart | Di database | Tes |
| :---- | :---- | :---- | :---- |
| Urutan status | canTransition di report\_status.dart | Trigger sebelum update menolak loncat status | Dilaporkan ke Diangkut ditolak |
| Duplikat 50 m dan 24 jam | findDuplicate di duplicate.dart | Fungsi haversine di SQL, dipanggil trigger sebelum insert | 33 m dan 2 jam duplikat; 111 m bukan |
| Terlambat 48 jam | isOverdue di overdue.dart | Kolom hitung atau view dari dibuat\_pada | Pas 48 jam terlambat, 47 jam 59 menit belum |
| Poin 10 | pointsForTransition di points.dart | Trigger saat status menjadi Selesai menambah poin sekali | Poin tidak ganda karena Selesai status akhir |

Haversine di SQL memakai rumus dan jari-jari bumi yang sama dengan Dart (6.371.000 m). Kasus uji yang sama dijalankan di keduanya agar hasilnya tidak berbeda.

## **Fitur AI on-device**

AI hanya memberi saran kepada petugas; status dan poin tetap ditentukan aturan pasti. Akurasinya untuk foto sampah belum diuji, jadi tahap ini mulai dengan percobaan foto sampel.

1. Warga mengambil foto; ML Kit Image Labeling (model dasar, bawaan paket) memberi label dan skor di HP.  
2. Aplikasi memeriksa apakah ada label yang berkaitan dengan sampah. Daftar labelnya ditentukan setelah mencoba foto sampel, bukan ditebak sekarang.  
3. Hasil (ya, ragu, atau tidak) disimpan di ai\_label dan ai\_skor, lalu tampil sebagai saran di panel petugas.  
4. Urgensi memakai aturan sederhana: kata kunci di keterangan (misalnya sungai atau jalan) dan jumlah laporan di sekitar titik yang sama.

Jika ML Kit gagal atau tidak mengembalikan label, kolom AI dibiarkan kosong dan laporan tetap diproses manual. ML Kit hanya mendukung Android dan iOS, bukan web.

Uji: kumpulkan 10–15 foto (sampah, bukan sampah, buram) dan catat berapa yang tepat. Bila hasilnya kurang, cadangannya model klasifikasi dari Teachable Machine (TFLite), tambahan kerja sekitar 1–2 hari.

## **Risiko dan pertanyaan terbuka**

* Label ML Kit mungkin kurang cocok untuk sampah liar: uji foto sampel di awal tahap 6, cadangannya Teachable Machine.  
* GPS kurang akurat di dalam ruangan: tampilkan akurasi lokasi dan sediakan pemilihan titik manual di peta untuk pengujian.  
* Haversine di SQL dan Dart bisa berbeda hasil: jalankan tiga contoh uji yang sama di keduanya.  
* Waktu dua minggu ketat: tahap AI boleh dipangkas, bagian wajib tidak.  
* Tes Dart belum pernah dijalankan dengan Flutter: jalankan flutter test di hari pertama.  
* Admin web menambah beban kerja: bila waktu mepet, kerjakan kode undangan dan halaman ringkasan dulu, formulir pengajuan menyusul.

Pertanyaan yang perlu dijawab kelompok atau dosen:

* ☐ Apakah AI on-device (ML Kit) memenuhi maksud "menerapkan AI" dari dosen?  
* ☐ Apakah laporan Ditolak atau Selesai ikut dihitung saat mengecek duplikat? (Saat ini ya, mengikuti bunyi aturan.)  
* ☐ Apakah laporan Ditolak tidak pernah ditandai Terlambat? (Saat ini ya.)  
* ☐ Apakah pembagian tugas di atas disetujui?  
* ☐ Apakah "kontributor" berarti warga yang pernah melapor, atau semua warga terdaftar?  
* ☐ Cukup notifikasi di dalam aplikasi untuk hasil pengajuan petugas, atau perlu notifikasi push?