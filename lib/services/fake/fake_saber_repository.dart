import 'package:saber/services/repositories/saber_repository.dart';
import 'fake_demo_data.dart';
import 'fake_saber_state.dart';
import 'mixins/fake_admin_mixin.dart';
import 'mixins/fake_auth_mixin.dart';
import 'mixins/fake_kode_undangan_mixin.dart';
import 'mixins/fake_laporan_mixin.dart';
import 'mixins/fake_notifikasi_mixin.dart';
import 'mixins/fake_pengajuan_mixin.dart';
import 'mixins/fake_profil_mixin.dart';

/// Implementasi [SaberRepository] yang menyimpan data di memori perangkat.
///
/// Tidak pernah mengirim apa pun ke Supabase dan tidak pernah menulis ke
/// berkas SQL. Dipakai selama backend belum tersedia dan untuk menjalankan
/// aplikasi dalam mode demo.
///
/// Data laporan disimpan juga ke penyimpanan lokal perangkat, jadi laporan
/// yang sudah dikirim tetap ada setelah aplikasi ditutup dan dibuka lagi.
///
/// Tiap domain punya mixin sendiri di folder `mixins/`, supaya tiap bagian
/// mudah dibaca dan diubah terpisah.
class FakeSaberRepository extends FakeSaberState
    with
        FakeAuthMixin,
        FakeProfilMixin,
        FakeLaporanMixin,
        FakePengajuanMixin,
        FakeNotifikasiMixin,
        FakeKodeUndanganMixin,
        FakeAdminMixin
    implements SaberRepository {
  FakeSaberRepository({
    bool demo = false,
    super.clock,
    super.penyimpanan,
  }) {
    if (demo) isiDataDemo(this);
  }
}
