import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'widgets/daftar_kelompok.dart';

/// Daftar notifikasi dalam aplikasi (T32).
///
/// Isinya perubahan status laporan milik pengguna, poin, dan status pengajuan
/// sebagai petugas.
class NotifikasiPage extends StatefulWidget {
  const NotifikasiPage({super.key});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  late Future<List<Notifikasi>> _daftar = _muat();

  Future<List<Notifikasi>> _muat() {
    final SaberRepository repo = SaberScope.of(context);
    return repo.daftarNotifikasi(repo.idPengguna);
  }

  Future<void> _tandaiDibaca() async {
    final SaberRepository repo = SaberScope.of(context);
    await repo.tandaiNotifikasiDibaca(repo.idPengguna);
    if (!mounted) return;
    setState(() {
      _daftar = _muat();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Notifikasi>>(
        future: _daftar,
        builder: (
          BuildContext context,
          AsyncSnapshot<List<Notifikasi>> snapshot,
        ) {
          final List<Notifikasi> daftar = snapshot.data ?? const <Notifikasi>[];
          final int belumDibaca = daftar.where((Notifikasi n) => !n.dibaca).length;

          return Column(
            children: [
              SaberPageHeader(
                judul: 'Notifikasi',
                subjudul: '$belumDibaca belum dibaca',
                leading: SaberHeaderIconButton(
                  ikon: Icons.chevron_left,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                trailing: belumDibaca == 0
                    ? null
                    : TextButton(
                        onPressed: _tandaiDibaca,
                        style: TextButton.styleFrom(
                          foregroundColor: SaberColors.onPrimary,
                        ),
                        child: Text(
                          'Tandai dibaca',
                          style: SaberTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SaberColors.onPrimary,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const SaberLoading()
                    : daftar.isEmpty
                        ? const SaberEmptyState(
                            judul: 'Belum ada notifikasi',
                            deskripsi:
                                'Perubahan status laporan dan hasil pengajuan '
                                'petugas muncul di sini.',
                            ikon: Icons.notifications_none,
                          )
                        : DaftarKelompok(notifikasi: daftar),
              ),
            ],
          );
        },
      ),
    );
  }
}

