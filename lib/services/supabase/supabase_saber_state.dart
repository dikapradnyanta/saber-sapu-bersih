import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/admin_repository.dart';
import 'package:saber/services/repositories/auth_repository.dart';
import 'package:saber/services/repositories/kode_undangan_repository.dart';
import 'package:saber/services/repositories/laporan_repository.dart';
import 'package:saber/services/repositories/notifikasi_repository.dart';
import 'package:saber/services/repositories/pengajuan_repository.dart';
import 'package:saber/services/repositories/profil_repository.dart';

/// Keadaan bersama repository Supabase.
///
/// Menyimpan client Supabase dan profil yang sedang login, supaya mixin per
/// domain di folder `mixins/` bisa memakainya.
abstract class SupabaseSaberState
    implements
        AuthRepository,
        ProfilRepository,
        LaporanRepository,
        PengajuanRepository,
        NotifikasiRepository,
        KodeUndanganRepository,
        AdminRepository {
  SupabaseSaberState({sb.SupabaseClient? client})
      : client = client ?? sb.Supabase.instance.client;

  /// Client Supabase yang dipakai semua operasi.
  final sb.SupabaseClient client;

  /// Profil akun yang sedang masuk, null kalau belum ada sesi.
  Profile? pengguna;

  /// Stream lokal untuk memberi tahu UI segera setelah mutasi laporan berhasil.
  final StreamController<void> perubahanLaporanLokal =
      StreamController<void>.broadcast();

  /// Ambil profil satu akun dari tabel `profiles`.
  ///
  /// Dipakai oleh sesi masuk dan oleh mixin profil.
  Future<Profile> profilUser(String id);

  /// Ubah baris tabel `petugas_applications` menjadi model.
  PetugasApplication pengajuanDariBaris(Map<String, dynamic> baris);
}
