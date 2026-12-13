import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';

/// Dashboard admin: ringkasan angka, grafik mingguan, eskalasi, kode aktif,
/// dan pengajuan petugas yang menunggu.
class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key, this.onBukaEskalasi});

  /// Dipanggil saat tombol "Buka Peta Eskalasi" ditekan.
  final VoidCallback? onBukaEskalasi;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<_DataAdmin> _data = _muat();

  Future<_DataAdmin> _muat() async {
    final SaberRepository repo = SaberScope.of(context);
    final List<Object> hasil = await Future.wait<Object>([
      repo.daftarLaporan(),
      repo.daftarPengajuanPetugas(),
      repo.daftarKodeUndangan(),
    ]);
    return _DataAdmin(
      laporan: hasil[0] as List<Report>,
      pengajuan: hasil[1] as List<PetugasApplication>,
      kode: hasil[2] as List<InviteCode>,
    );
  }

  void _muatUlang() => setState(() => _data = _muat());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DataAdmin>(
      future: _data,
      builder: (BuildContext context, AsyncSnapshot<_DataAdmin> snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final _DataAdmin data = snapshot.data!;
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
                  onPressed: _muatUlang,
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
                  _KartuMingguan(stats: stats),
                  _KartuPengajuan(pengajuan: menunggu, onRefresh: _muatUlang),
                ];
                final List<Widget> kanan = [
                  _KartuEskalasi(stats: stats, onBuka: widget.onBukaEskalasi),
                  _KartuKodeAktif(kode: kodeAktif),
                  _KartuProgres(stats: stats),
                  _KartuRespons(stats: stats),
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

/// Data yang dipakai dashboard.
class _DataAdmin {
  const _DataAdmin({
    required this.laporan,
    required this.pengajuan,
    required this.kode,
  });

  final List<Report> laporan;
  final List<PetugasApplication> pengajuan;
  final List<InviteCode> kode;
}

class _KartuMingguan extends StatelessWidget {
  const _KartuMingguan({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Analitik Laporan Mingguan',
                  style: SaberTypography.titleMd.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
              ),
              AdminChip(
                label: '${stats.persenTuntas.round()}% tuntas',
                warna: SaberColors.primary,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          AdminBarChart(nilai: stats.laporanPerHari, label: stats.labelHari),
        ],
      ),
    );
  }
}

class _KartuEskalasi extends StatelessWidget {
  const _KartuEskalasi({required this.stats, this.onBuka});

  final AdminStats stats;
  final VoidCallback? onBuka;

  @override
  Widget build(BuildContext context) {
    final String wilayah = stats.petaEskalasi.isEmpty
        ? 'Tidak ada titik terlambat'
        : boroughDariTitik(
            stats.petaEskalasi.first.lat,
            stats.petaEskalasi.first.lon,
          );
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Eskalasi Pos',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            '${stats.terlambat} Titik Lewat 48 Jam',
            style: SaberTypography.headlineLg.copyWith(
              color: SaberColors.statusTerlambat,
            ),
          ),
          Text(
            wilayah,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onBuka,
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('Buka Peta Eskalasi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SaberColors.primaryDark,
                side: const BorderSide(color: SaberColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuKodeAktif extends StatelessWidget {
  const _KartuKodeAktif({required this.kode});

  final List<InviteCode> kode;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kode Aktif',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              Text(
                '${kode.length} aktif',
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          if (kode.isEmpty)
            Text(
              'Belum ada kode undangan yang aktif.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (final InviteCode k in kode.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            k.kode,
                            style: SaberTypography.monoMd.copyWith(
                              color: SaberColors.textPrimary,
                            ),
                          ),
                          Text(
                            k.wilayah ?? 'Tanpa wilayah',
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.textVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${k.terpakai}/${k.kuota}',
                      style: SaberTypography.labelLg.copyWith(
                        color: SaberColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _KartuPengajuan extends StatelessWidget {
  const _KartuPengajuan({required this.pengajuan, required this.onRefresh});

  final List<PetugasApplication> pengajuan;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pengajuan Petugas',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              Text(
                '${pengajuan.length} menunggu',
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          if (pengajuan.isEmpty)
            Text(
              'Tidak ada pengajuan yang menunggu.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (final PetugasApplication p in pengajuan.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    AdminAvatar(nama: p.namaLengkap),
                    const SizedBox(width: SaberSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.namaLengkap,
                            style: SaberTypography.titleMd.copyWith(
                              color: SaberColors.textPrimary,
                            ),
                          ),
                          Text(
                            p.instansi,
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.textVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdminOutlineButton(
                      label: 'Terima',
                      onPressed: () => _proses(context, p, PengajuanStatus.disetujui),
                    ),
                    const SizedBox(width: 8),
                    AdminOutlineButton(
                      label: 'Tolak',
                      warna: SaberColors.statusTerlambat,
                      onPressed: () => _proses(context, p, PengajuanStatus.ditolak),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _proses(
    BuildContext context,
    PetugasApplication p,
    PengajuanStatus status,
  ) async {
    await SaberScope.of(context).prosesPengajuanPetugas(
      pengajuanId: p.id,
      status: status,
    );
    onRefresh();
  }
}

class _KartuProgres extends StatelessWidget {
  const _KartuProgres({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progres Penanganan',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          Center(child: AdminProgressGauge(nilai: stats.persenTuntas, label: 'Laporan Selesai')),
          const SizedBox(height: SaberSpacing.md),
          Wrap(
            spacing: SaberSpacing.sm,
            runSpacing: SaberSpacing.sm,
            children: [
              AdminChip(
                label: 'Tuntas ${stats.tuntas}',
                warna: SaberColors.statusSelesai,
              ),
              AdminChip(
                label: 'Diangkut ${stats.diakut}',
                warna: SaberColors.statusDiangkut,
              ),
              AdminChip(
                label: 'Menunggu ${stats.perluTindakan}',
                warna: SaberColors.statusDilaporkan,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KartuRespons extends StatelessWidget {
  const _KartuRespons({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final Duration? d = stats.rataRespons;
    final String teks = d == null
        ? '--:--:--'
        : '${d.inHours.toString().padLeft(2, '0')}:'
            '${(d.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return AdminCard(
      color: SaberColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rata-rata Respons',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.onPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            teks,
            style: SaberTypography.displayLg.copyWith(
              color: SaberColors.onPrimary,
              fontSize: 30,
            ),
          ),
          Text(
            'Target maksimal 48 jam',
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.onPrimary.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
