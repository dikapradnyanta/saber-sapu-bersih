import 'package:saber/models/notifikasi.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Notifikasi dalam aplikasi, versi in-memory.
mixin FakeNotifikasiMixin on FakeSaberState {
  @override
  Future<List<Notifikasi>> daftarNotifikasi(String userId) async {
    final List<Notifikasi> hasil = notifikasi
        .where((Notifikasi n) => n.userId == userId)
        .toList();

    hasil.sort((Notifikasi a, Notifikasi b) => b.waktu.compareTo(a.waktu));
    return List.unmodifiable(hasil);
  }

  @override
  Future<void> tandaiNotifikasiDibaca(String userId) async {
    for (int i = 0; i < notifikasi.length; i++) {
      if (notifikasi[i].userId == userId) {
        notifikasi[i] = notifikasi[i].copyWith(dibaca: true);
      }
    }
  }
}
