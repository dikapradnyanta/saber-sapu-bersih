import 'package:saber/models/profil.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Pembacaan profil pengguna, versi in-memory.
mixin FakeProfilMixin on FakeSaberState {
  @override
  Future<List<Profile>> daftarProfil() async => List.unmodifiable(profiles);

  @override
  Future<Profile?> profil(String id) async {
    for (final Profile p in profiles) {
      if (p.id == id) return p;
    }
    return null;
  }
}
