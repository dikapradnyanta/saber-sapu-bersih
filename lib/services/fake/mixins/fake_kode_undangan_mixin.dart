import 'package:saber/models/kode_undangan.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Kode undangan petugas, versi in-memory.
mixin FakeKodeUndanganMixin on FakeSaberState {
  @override
  Future<bool> pakaiKodeUndangan({
    required String kode,
    required String userId,
  }) async {
    final String kunci = kode.trim().toUpperCase();
    final int index = kodeUndangan.indexWhere((InviteCode k) => k.kode == kunci);
    if (index < 0) return false;

    final InviteCode kodeAktif = kodeUndangan[index];
    if (!kodeAktif.bisaDipakai(clock())) {
      return false;
    }

    kodeUndangan[index] = kodeAktif.copyWith(
      dipakaiOleh: kodeAktif.dipakaiOleh ?? userId,
      dipakaiPada: kodeAktif.dipakaiPada ?? clock(),
      terpakai: kodeAktif.terpakai + 1,
    );

    // Peran diubah server, jadi perubahan di sini meniru efek fungsi database.
    final int profilIndex = profiles.indexWhere((Profile p) => p.id == userId);
    if (profilIndex >= 0) {
      profiles[profilIndex] =
          profiles[profilIndex].copyWith(role: UserRole.petugas);
    }
    if (pengguna?.id == userId) {
      pengguna = pengguna!.copyWith(role: UserRole.petugas);
    }
    return true;
  }

  @override
  Future<List<InviteCode>> daftarKodeUndangan() async =>
      List.unmodifiable(kodeUndangan);

  @override
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  }) async {
    final String acak = DateTime.now()
        .microsecondsSinceEpoch
        .toRadixString(36)
        .toUpperCase()
        .padLeft(6, '0');
    final String kode = 'SB${acak.substring(acak.length - 6)}';
    kodeUndangan.insert(
      0,
      InviteCode(
        kode: kode,
        dibuatOleh: pengguna?.id ?? 'admin-1',
        kedaluwarsaPada: clock().add(masaBerlaku),
        wilayah: wilayah,
        kuota: kuota < 1 ? 1 : kuota,
      ),
    );
    return kode;
  }

  @override
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  }) async {
    final int index = kodeUndangan.indexWhere((InviteCode k) => k.kode == kode);
    if (index < 0) return;
    kodeUndangan[index] = kodeUndangan[index].copyWith(status: status);
  }

  @override
  Future<void> hapusKodeUndangan(String kode) async {
    kodeUndangan.removeWhere((InviteCode k) => k.kode == kode);
  }
}
