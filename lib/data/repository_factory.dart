import '../core/app_env.dart';
import 'fake/fake_saber_repository.dart';
import 'repositories.dart';

/// Sumber data yang dipakai aplikasi.
///
/// Selama backend Supabase belum ada, aplikasi memakai data in-memory.
/// Begitu `SupabaseSaberRepository` tersedia, cukup ganti isi fungsi ini:
/// tidak ada layar yang perlu disentuh.
SaberRepository createSaberRepository() {
  if (AppEnv.hasSupabase) {
    throw UnimplementedError(
      'SupabaseSaberRepository belum dibuat. Lihat docs/rencana-implementasi.md tahap 2.',
    );
  }
  return FakeSaberRepository(demo: AppEnv.demoMode);
}
