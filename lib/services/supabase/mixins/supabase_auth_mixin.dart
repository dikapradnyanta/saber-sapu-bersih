import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Operasi sesi masuk dan akun.
mixin SupabaseAuthMixin on SupabaseSaberState {
  @override
  Profile? get penggunaSaatIni => pengguna;

  /// Memulihkan sesi dari storage Supabase saat aplikasi dibuka lagi.
  Future<void> pulihkanSesi() async {
    final String? uid = client.auth.currentUser?.id;
    if (uid == null) return;
    try {
      pengguna = await profilUser(uid);
    } catch (_) {
      pengguna = null;
    }
  }

  @override
  Future<Profile> masuk({required String email, required String sandi}) async {
    try {
      final sb.AuthResponse res = await client.auth.signInWithPassword(
        email: email.trim(),
        password: sandi,
      );
      final sb.User? user = res.user;
      if (user == null) {
        throw const AuthException('Email atau kata sandi salah');
      }
      pengguna = await profilUser(user.id);
      return pengguna!;
    } on AuthException {
      rethrow;
    } on sb.AuthException catch (e) {
      throw AuthException(e.message);
    } catch (_) {
      throw const AuthException('Gagal masuk. Cek email dan kata sandi.');
    }
  }

  @override
  Future<Profile> daftarAkun({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    if (nama.trim().isEmpty || email.trim().isEmpty || sandi.isEmpty) {
      throw const AuthException('Nama, email, dan kata sandi wajib diisi');
    }
    final sb.AuthResponse res = await client.auth.signUp(
      email: email.trim(),
      password: sandi,
      data: {'nama': nama.trim()},
    );
    final sb.User? user = res.user;
    if (user == null) {
      throw const AuthException('Pendaftaran gagal. Coba lagi.');
    }
    if (res.session == null) {
      throw const AuthException(
        'Akun dibuat. Cek email untuk konfirmasi, lalu masuk.',
      );
    }
    pengguna = await profilUser(user.id);
    return pengguna!;
  }

  @override
  Future<void> keluar() async {
    await client.auth.signOut();
    pengguna = null;
  }
}
