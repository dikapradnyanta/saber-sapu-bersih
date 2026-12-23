import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Pengajuan sebagai petugas.
mixin SupabasePengajuanMixin on SupabaseSaberState {
  @override
  Future<PetugasApplication> ajukanPetugas({
    required String userId,
    required String namaLengkap,
    required String instansi,
    required String noHp,
    required String noIdentitas,
    required String alasan,
    String? dokumenUrl,
  }) async {
    final Map<String, dynamic> baris = await client
        .from('petugas_applications')
        .insert({
          'nama_lengkap': namaLengkap,
          'instansi': instansi,
          'no_hp': noHp,
          'no_identitas': noIdentitas,
          'alasan': alasan,
          'dokumen_path': dokumenUrl,
        })
        .select()
        .single();
    return pengajuanDariBaris(baris);
  }

  @override
  Future<PetugasApplication?> pengajuanPetugas(String userId) async {
    final Map<String, dynamic>? baris = await client
        .from('petugas_applications')
        .select()
        .eq('user_id', userId)
        .order('dibuat_pada', ascending: false)
        .limit(1)
        .maybeSingle();
    return baris == null ? null : pengajuanDariBaris(baris);
  }

  /// Ubah baris tabel `petugas_applications` menjadi model.
  @override
  PetugasApplication pengajuanDariBaris(Map<String, dynamic> baris) =>
      PetugasApplication(
        id: baris['id'] as String,
        userId: baris['user_id'] as String,
        namaLengkap: (baris['nama_lengkap'] as String?) ?? '',
        instansi: (baris['instansi'] as String?) ?? '',
        noHp: (baris['no_hp'] as String?) ?? '',
        noIdentitas: (baris['no_identitas'] as String?) ?? '',
        alasan: (baris['alasan'] as String?) ?? '',
        status: _statusPengajuanDariTeks(baris['status'] as String?),
        dibuatPada: DateTime.parse(baris['dibuat_pada'] as String).toLocal(),
        dokumenUrl: baris['dokumen_path'] as String?,
        catatanAdmin: baris['catatan_admin'] as String?,
        diprosesOleh: baris['diproses_oleh'] as String?,
        diprosesPada: baris['diproses_pada'] == null
            ? null
            : DateTime.parse(baris['diproses_pada'] as String).toLocal(),
      );

  static PengajuanStatus _statusPengajuanDariTeks(String? teks) => switch (teks) {
        'Disetujui' => PengajuanStatus.disetujui,
        'Ditolak' => PengajuanStatus.ditolak,
        _ => PengajuanStatus.menunggu,
      };
}
