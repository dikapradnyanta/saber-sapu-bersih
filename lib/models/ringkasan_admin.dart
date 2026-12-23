/// Ringkasan angka untuk dashboard admin.
class RingkasanAdmin {
  const RingkasanAdmin({
    required this.jumlahPetugas,
    required this.jumlahKontributor,
    required this.pengajuanMenunggu,
  });

  /// Jumlah profil dengan peran petugas.
  final int jumlahPetugas;

  /// Jumlah warga yang pernah mengirim minimal satu laporan.
  final int jumlahKontributor;

  /// Jumlah pengajuan petugas yang masih menunggu.
  final int pengajuanMenunggu;

  /// Ubah ringkasan menjadi peta yang bisa disimpan.
  Map<String, dynamic> toMap() => <String, dynamic>{
        'jumlah_petugas': jumlahPetugas,
        'jumlah_kontributor': jumlahKontributor,
        'pengajuan_menunggu': pengajuanMenunggu,
      };

  /// Baca ringkasan dari peta hasil penyimpanan.
  factory RingkasanAdmin.fromMap(Map<String, dynamic> map) => RingkasanAdmin(
        jumlahPetugas: (map['jumlah_petugas'] as num?)?.toInt() ?? 0,
        jumlahKontributor: (map['jumlah_kontributor'] as num?)?.toInt() ?? 0,
        pengajuanMenunggu: (map['pengajuan_menunggu'] as num?)?.toInt() ?? 0,
      );
}
