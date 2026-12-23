import 'package:saber/models/profil.dart';

/// Akses data profil pengguna.
abstract interface class ProfilRepository {
  Future<List<Profile>> daftarProfil();

  Future<Profile?> profil(String id);
}
