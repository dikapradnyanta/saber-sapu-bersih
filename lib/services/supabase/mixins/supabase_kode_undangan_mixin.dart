import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:saber/models/kode_undangan.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/services/repositories/repository_exceptions.dart';
import 'package:saber/services/supabase/supabase_saber_state.dart';

/// Kode undangan petugas.
mixin SupabaseKodeUndanganMixin on SupabaseSaberState {
  @override
  Future<bool> pakaiKodeUndangan({
    required String kode,
    required String userId,
  }) async {
    if (client.auth.currentUser == null) {
      throw const AuthException('Masuk terlebih dahulu untuk memakai kode undangan.');
    }
    try {
      await client.rpc('pakai_kode_undangan', params: {'p_kode': kode.trim()});
      final Profile profil = await profilUser(userId);
      pengguna = profil;
      return true;
    } on sb.PostgrestException catch (e) {
      if (e.code == 'SB010') {
        throw const AuthException('Masuk terlebih dahulu untuk memakai kode undangan.');
      }
      if (const {'SB011', 'SB012', 'SB013', 'SB014'}.contains(e.code)) {
        return false;
      }
      rethrow;
    }
  }

  @override
  Future<List<InviteCode>> daftarKodeUndangan() async {
    final List<Map<String, dynamic>> baris = await client
        .from('invite_codes')
        .select()
        .order('dibuat_pada', ascending: false);
    return baris
        .map((Map<String, dynamic> b) => InviteCode(
              kode: b['kode'] as String,
              dibuatOleh: (b['dibuat_oleh'] as String?) ?? '',
              kedaluwarsaPada:
                  DateTime.parse(b['berlaku_sampai'] as String).toLocal(),
              dipakaiOleh: b['dipakai_oleh'] as String?,
              dipakaiPada: b['dipakai_pada'] == null
                  ? null
                  : DateTime.parse(b['dipakai_pada'] as String).toLocal(),
              wilayah: b['wilayah'] as String?,
              kuota: (b['kuota'] as num?)?.toInt() ?? 1,
              terpakai: (b['terpakai'] as num?)?.toInt() ?? 0,
              status: _statusKode(b['status'] as String?),
            ))
        .toList();
  }

  @override
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  }) async {
    final int jam = masaBerlaku.inHours < 1 ? 1 : masaBerlaku.inHours;
    final String kode = await client.rpc(
      'buat_kode_undangan',
      params: {
        'p_wilayah': wilayah,
        'p_kuota': kuota < 1 ? 1 : kuota,
        'p_berlaku_jam': jam,
      },
    );
    return kode;
  }

  @override
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  }) async {
    await client
        .from('invite_codes')
        .update({'status': switch (status) {
            KodeStatus.aktif => 'aktif',
            KodeStatus.dicabut => 'dicabut',
            KodeStatus.arsip => 'arsip',
          }})
        .eq('kode', kode);
  }

  @override
  Future<void> hapusKodeUndangan(String kode) async {
    await client.from('invite_codes').delete().eq('kode', kode);
  }

  KodeStatus _statusKode(String? teks) => switch (teks) {
        'dicabut' => KodeStatus.dicabut,
        'arsip' => KodeStatus.arsip,
        _ => KodeStatus.aktif,
      };
}
