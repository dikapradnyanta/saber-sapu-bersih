import 'package:saber/services/repositories/saber_repository.dart';
import 'mixins/supabase_admin_mixin.dart';
import 'mixins/supabase_auth_mixin.dart';
import 'mixins/supabase_kode_undangan_mixin.dart';
import 'mixins/supabase_laporan_mixin.dart';
import 'mixins/supabase_notifikasi_mixin.dart';
import 'mixins/supabase_pengajuan_mixin.dart';
import 'mixins/supabase_profil_mixin.dart';
import 'supabase_saber_state.dart';

/// Implementasi [SaberRepository] yang memakai Supabase.
///
/// Aturan bisnis ditegakkan database (RLS, trigger, fungsi), jadi kelas ini
/// hanya menerjemahkan baris tabel menjadi model dan sebaliknya.
///
/// Tiap domain punya mixin sendiri di folder `mixins/`, supaya tiap bagian
/// mudah dibaca dan diubah terpisah.
class SupabaseSaberRepository extends SupabaseSaberState
    with
        SupabaseAuthMixin,
        SupabaseProfilMixin,
        SupabaseLaporanMixin,
        SupabasePengajuanMixin,
        SupabaseNotifikasiMixin,
        SupabaseKodeUndanganMixin,
        SupabaseAdminMixin
    implements SaberRepository {
  SupabaseSaberRepository({super.client});
}
