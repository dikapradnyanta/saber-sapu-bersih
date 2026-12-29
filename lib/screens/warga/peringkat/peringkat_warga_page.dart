import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'widgets/lembar_peringkat.dart';
import 'widgets/panggung.dart';
import 'periode.dart';

/// Papan peringkat warga (T26), mengikuti desain Stitch.
///
/// Tiga teratas tampil di panggung hijau, sisanya di lembar putih di
/// bawahnya, dan posisi pengguna sendiri selalu dijejaki di baris bawah.
class PeringkatWargaPage extends StatefulWidget {
  const PeringkatWargaPage({
    super.key,
    this.currentUserId,
  });

  /// ID pengguna yang sedang login (untuk baris sendiri).
  final String? currentUserId;

  @override
  State<PeringkatWargaPage> createState() => _PeringkatWargaPageState();
}

class _PeringkatWargaPageState extends State<PeringkatWargaPage> {
  Periode _periode = Periode.bulanan;
  String _kecamatan = 'Denpasar';

  @override
  void initState() {
    super.initState();
    _muatKecamatan();
  }

  /// Kecamatan diambil dari alamat tersimpan, sama seperti header beranda.
  Future<void> _muatKecamatan() async {
    final AlamatRingkas? tersimpan = await CacheAlamat.baca();
    if (tersimpan == null || !mounted) return;
    setState(() => _kecamatan = tersimpan.kecamatan);
  }

  int _poin(Profile p) => switch (_periode) {
        Periode.mingguan => p.poinMingguan,
        Periode.bulanan => p.poinBulanan,
        Periode.semua => p.poin,
      };

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Peringkat Warga',
            subjudul: '$_kecamatan · ${_periode.ringkas}',
            trailing: SaberHeaderIconButton(
              ikon: Icons.notifications_none,
              onPressed: () => Navigator.of(context).pushNamed(SaberRoutes.notifikasi),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Profile>>(
              future: repo.daftarProfil(),
              builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SaberLoading();
                }
                if (snapshot.hasError) {
                  return SaberEmptyState(
                    judul: 'Gagal memuat peringkat',
                    deskripsi: '${snapshot.error}',
                    ikon: Icons.error_outline,
                  );
                }

                final List<Profile> semua = [...?snapshot.data]
                    .where((Profile p) => p.role == UserRole.warga)
                    .toList()
                  ..sort(
                    (Profile a, Profile b) {
                      final int cmp = _poin(b).compareTo(_poin(a));
                      if (cmp != 0) return cmp;
                      return a.nama.compareTo(b.nama);
                    },
                  );

                if (semua.isEmpty) {
                  return const SaberEmptyState(
                    judul: 'Peringkat masih kosong',
                    deskripsi:
                        'Poin akan muncul di sini setelah laporan pertama selesai diangkut.',
                    ikon: Icons.leaderboard_outlined,
                  );
                }

                final String? idSaya = widget.currentUserId ?? repo.penggunaSaatIni?.id;

                return Column(
                  children: [
                    Panggung(
                      profil: semua.take(3).toList(),
                      periode: _periode,
                      poin: _poin,
                      onUbahPeriode: (Periode p) => setState(() => _periode = p),
                    ),
                    // Latar hijau di belakang sudut membulat lembar putih agar
                    // menyatu dengan bagian bawah panggung tanpa celah di bawah.
                    Expanded(
                      child: ColoredBox(
                        color: const Color(0xFF3FCB2B),
                        child: LembarPeringkat(
                          profil: semua,
                          idSaya: idSaya,
                          poin: _poin,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
