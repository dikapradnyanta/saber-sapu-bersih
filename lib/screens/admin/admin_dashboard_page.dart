import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';
import 'widgets/admin_dashboard_data.dart';
import 'widgets/admin_dashboard_kartu_eskalasi.dart';
import 'widgets/admin_dashboard_kartu_kode_aktif.dart';
import 'widgets/admin_dashboard_kartu_mingguan.dart';
import 'widgets/admin_dashboard_kartu_pengajuan.dart';
import 'widgets/admin_dashboard_kartu_progres.dart';
import 'widgets/admin_dashboard_kartu_respons.dart';

/// Dashboard admin: ringkasan angka, grafik mingguan, eskalasi, kode aktif,
/// dan pengajuan petugas yang menunggu.
class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    this.onBukaEskalasi,
    this.onBuatKode,
  });

  /// Dipanggil saat tombol "Buka Peta Eskalasi" ditekan.
  final VoidCallback? onBukaEskalasi;

  /// Dipanggil saat tombol "Buat Kode" ditekan.
  final VoidCallback? onBuatKode;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<DashboardData> _data = _muat();

  Future<DashboardData> _muat() async {
    final SaberRepository repo = SaberScope.of(context);
    final List<Object> hasil = await Future.wait<Object>([
      repo.daftarLaporan(),
      repo.daftarPengajuanPetugas(),
      repo.daftarKodeUndangan(),
    ]);
    return DashboardData(
      laporan: hasil[0] as List<Report>,
      pengajuan: hasil[1] as List<PetugasApplication>,
      kode: hasil[2] as List<InviteCode>,
    );
  }

  void _muatUlang() => setState(() => _data = _muat());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DashboardData>(
      future: _data,
      builder: (BuildContext context, AsyncSnapshot<DashboardData> snapshot) {
        if (!snapshot.hasData) {
          return const SaberLoading();
        }
        final DashboardData data = snapshot.data!;
        final AdminStats stats = hitungAdminStats(laporan: data.laporan);
        final List<PetugasApplication> menunggu = data.pengajuan
            .where((PetugasApplication p) => p.status == PengajuanStatus.menunggu)
            .toList();
        final List<InviteCode> kodeAktif = data.kode
            .where((InviteCode k) => k.bisaDipakai(DateTime.now()))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Dashboard',
              deskripsi:
                  'Pantau laporan sampah liar, pengajuan petugas, dan kode undangan dalam satu layar.',
              aksi: [
                AdminOutlineButton(
                  label: 'Buat Kode',
                  ikon: Icons.add,
                  onPressed: widget.onBuatKode ?? _muatUlang,
                ),
                AdminPrimaryButton(
                  label: 'Ekspor Data',
                  ikon: Icons.download_outlined,
                  onPressed: _muatUlang,
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            AdminKpiGrid(
              kartu: [
                AdminKpiCard(
                  label: 'Total Laporan',
                  nilai: '${stats.total}',
                  keterangan: '${stats.perluTindakan} perlu tindakan',
                  ikon: Icons.north_east,
                  utama: true,
                ),
                AdminKpiCard(
                  label: 'Laporan Tuntas',
                  nilai: '${stats.tuntas}',
                  keterangan: 'Naik dari bulan lalu',
                  ikon: Icons.north_east,
                ),
                AdminKpiCard(
                  label: 'Sedang Diangkut',
                  nilai: '${stats.diakut}',
                  keterangan: 'Armada beroperasi di lapangan',
                  ikon: Icons.north_east,
                ),
                AdminKpiCard(
                  label: 'Terlambat (>48j)',
                  nilai: '${stats.terlambat}',
                  keterangan: 'Perlu eskalasi segera',
                  ikon: Icons.north_east,
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final bool lebar = c.maxWidth > 900;
                final List<Widget> kiri = [
                  DashboardKartuMingguan(stats: stats),
                  DashboardKartuPengajuan(pengajuan: menunggu, onRefresh: _muatUlang),
                ];
                final List<Widget> kanan = [
                  DashboardKartuEskalasi(stats: stats, onBuka: widget.onBukaEskalasi),
                  DashboardKartuKodeAktif(kode: kodeAktif),
                  DashboardKartuProgres(stats: stats),
                  DashboardKartuRespons(stats: stats),
                ];
                if (!lebar) {
                  return Column(
                    children: [
                      for (final Widget w in [...kiri, ...kanan]) ...[
                        w,
                        const SizedBox(height: SaberSpacing.lg),
                      ],
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _kolom(kiri)),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 4, child: _kolom(kanan)),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _kolom(List<Widget> children) => Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const SizedBox(height: SaberSpacing.lg),
          ],
        ],
      );
}
