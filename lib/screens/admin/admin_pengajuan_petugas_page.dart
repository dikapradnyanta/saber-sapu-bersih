import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_widgets.dart';
import 'widgets/admin_pengajuan_daftar.dart';
import 'widgets/admin_pengajuan_detail.dart';

/// Antrean pengajuan petugas: daftar di kiri, detail calon di kanan.
///
/// Sesuai desain Stitch "Pengajuan Petugas Admin".
class AdminPengajuanPetugasPage extends StatefulWidget {
  const AdminPengajuanPetugasPage({super.key});

  @override
  State<AdminPengajuanPetugasPage> createState() =>
      _AdminPengajuanPetugasPageState();
}

class _AdminPengajuanPetugasPageState extends State<AdminPengajuanPetugasPage> {
  late Future<List<PetugasApplication>> _pengajuan = _muat();
  String _tab = 'Menunggu';
  String? _terpilih;

  Future<List<PetugasApplication>> _muat() =>
      SaberScope.of(context).daftarPengajuanPetugas();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PetugasApplication>>(
      future: _pengajuan,
      builder: (BuildContext context, AsyncSnapshot<List<PetugasApplication>> snapshot) {
        if (!snapshot.hasData) {
          return const SaberLoading();
        }
        final List<PetugasApplication> semua = snapshot.data!;
        final List<PetugasApplication> menunggu = semua
            .where((PetugasApplication p) => p.status == PengajuanStatus.menunggu)
            .toList();
        final List<PetugasApplication> disetujui = semua
            .where((PetugasApplication p) => p.status == PengajuanStatus.disetujui)
            .toList();
        final List<PetugasApplication> ditolak = semua
            .where((PetugasApplication p) => p.status == PengajuanStatus.ditolak)
            .toList();

        final List<PetugasApplication> tampil = switch (_tab) {
          'Disetujui' => disetujui,
          'Ditolak' => ditolak,
          _ => menunggu,
        };
        final PetugasApplication? terpilih =
            tampil.where((PetugasApplication p) => p.id == _terpilih).firstOrNull ??
                (tampil.isEmpty ? null : tampil.first);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Pengajuan Petugas',
              deskripsi: 'Verifikasi berkas pendaftar sebelum meneruskan peran petugas.',
            ),
            const SizedBox(height: SaberSpacing.xl),
            Wrap(
              spacing: SaberSpacing.md,
              children: [
                ChoiceChip(
                  label: Text('Menunggu Verifikasi (${menunggu.length})'),
                  selected: _tab == 'Menunggu',
                  onSelected: (_) => setState(() {
                    _tab = 'Menunggu';
                    _terpilih = null;
                  }),
                ),
                ChoiceChip(
                  label: Text('Petugas Aktif (${disetujui.length})'),
                  selected: _tab == 'Disetujui',
                  onSelected: (_) => setState(() {
                    _tab = 'Disetujui';
                    _terpilih = null;
                  }),
                ),
                ChoiceChip(
                  label: Text('Ditolak (${ditolak.length})'),
                  selected: _tab == 'Ditolak',
                  onSelected: (_) => setState(() {
                    _tab = 'Ditolak';
                    _terpilih = null;
                  }),
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.lg),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget daftar = PengajuanDaftar(
                  pengajuan: tampil,
                  terpilih: terpilih?.id,
                  onPilih: (String id) => setState(() => _terpilih = id),
                );
                final Widget detail = PengajuanDetail(
                  pengajuan: terpilih,
                  onRefresh: () => setState(() => _pengajuan = _muat()),
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      daftar,
                      const SizedBox(height: SaberSpacing.lg),
                      detail,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: daftar),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 5, child: detail),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}
