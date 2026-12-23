/// Jenis notifikasi, dipakai untuk memilih ikon di layar.
enum NotifikasiJenis { laporan, poin, petugas, peringkat }

/// Notifikasi dalam aplikasi untuk pengguna.
class Notifikasi {  const Notifikasi({
    required this.id,
    required this.userId,
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.jenis,
    this.badge,
    this.dibaca = false,
  });

  final String id;
  final String userId;
  final String judul;
  final String pesan;
  final DateTime waktu;
  final NotifikasiJenis jenis;

  /// Label kecil di kanan, contoh "+10 poin".
  final String? badge;

  /// True kalau notifikasi sudah dibaca pengguna.
  final bool dibaca;

  Notifikasi copyWith({bool? dibaca}) => Notifikasi(
    id: id,
    userId: userId,
    judul: judul,
    pesan: pesan,
    waktu: waktu,
    jenis: jenis,
    badge: badge,
    dibaca: dibaca ?? this.dibaca,
  );

  /// Ubah notifikasi menjadi peta yang bisa disimpan.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'judul': judul,
        'pesan': pesan,
        'waktu': waktu.toIso8601String(),
        'jenis': jenis.name,
        'badge': badge,
        'dibaca': dibaca,
      };

  /// Baca notifikasi dari peta hasil penyimpanan.
  factory Notifikasi.fromMap(Map<String, dynamic> map) => Notifikasi(
        id: (map['id'] as String?) ?? '',
        userId: (map['user_id'] as String?) ?? '',
        judul: (map['judul'] as String?) ?? '',
        pesan: (map['pesan'] as String?) ?? '',
        waktu: DateTime.tryParse((map['waktu'] as String?) ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        jenis: NotifikasiJenis.values.firstWhere(
          (NotifikasiJenis j) => j.name == map['jenis'],
          orElse: () => NotifikasiJenis.laporan,
        ),
        badge: map['badge'] as String?,
        dibaca: (map['dibaca'] as bool?) ?? false,
      );
}
