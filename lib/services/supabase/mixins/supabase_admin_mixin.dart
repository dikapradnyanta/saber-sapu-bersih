import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/ringkasan_admin.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Khusus panel admin.
mixin SupabaseAdminMixin on SupabaseSaberState {
  @override
  Future<List<PetugasApplication>> daftarPengajuanPetugas() async {
    final List<Map<String, dynamic>> baris =
        await client.from('petugas_applications').select();
    return baris.map(pengajuanDariBaris).toList();
  }

  @override
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  }) async {
    final String fungsi =
        status == PengajuanStatus.disetujui ? 'setujui_pengajuan' : 'tolak_pengajuan';
    await client.rpc(fungsi, params: {
      'p_id': pengajuanId,
      'p_catatan': catatanAdmin,
    });
  }

  @override
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  }) async {
    await client.rpc(
      'tugaskan_petugas',
      params: {'p_laporan': laporanId, 'p_petugas': petugasId},
    );
  }

  @override
  Future<RingkasanAdmin?> ringkasanAdmin() async {
    final Map<String, dynamic>? baris =
        await client.from('ringkasan_admin').select().maybeSingle();
    if (baris == null) return null;
    return RingkasanAdmin(
      jumlahPetugas: (baris['jumlah_petugas'] as num?)?.toInt() ?? 0,
      jumlahKontributor: (baris['jumlah_kontributor'] as num?)?.toInt() ?? 0,
      pengajuanMenunggu: (baris['pengajuan_menunggu'] as num?)?.toInt() ?? 0,
    );
  }
}
