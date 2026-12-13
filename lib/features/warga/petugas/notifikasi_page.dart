import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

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
    return Scaffold(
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
                    ? const Center(child: CircularProgressIndicator())
                    : daftar.isEmpty
                        ? const SaberEmptyState(
                            judul: 'Belum ada notifikasi',
                            deskripsi:
                                'Perubahan status laporan dan hasil pengajuan '
                                'petugas muncul di sini.',
                            ikon: Icons.notifications_none,
                          )
                        : _DaftarKelompok(notifikasi: daftar),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Notifikasi dikelompokkan per periode: hari ini, minggu ini, dan lebih lama.
class _DaftarKelompok extends StatelessWidget {
  const _DaftarKelompok({required this.notifikasi});

  final List<Notifikasi> notifikasi;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime hariIni = DateTime(now.year, now.month, now.day);

    final List<Notifikasi> hari = notifikasi
        .where((Notifikasi n) => !n.waktu.isBefore(hariIni))
        .toList();
    final List<Notifikasi> minggu = notifikasi
        .where(
          (Notifikasi n) =>
              n.waktu.isBefore(hariIni) &&
              n.waktu.isAfter(hariIni.subtract(const Duration(days: 7))),
        )
        .toList();
    final List<Notifikasi> lama = notifikasi
        .where((Notifikasi n) => !n.waktu.isAfter(hariIni.subtract(const Duration(days: 7))))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
        SaberSpacing.pageMargin,
        SaberSpacing.xl,
      ),
      children: [
        if (hari.isNotEmpty) ...[
          _JudulKelompok(judul: 'Hari ini'),
          ...hari.map((Notifikasi n) => _BarisNotifikasi(notifikasi: n)),
        ],
        if (minggu.isNotEmpty) ...[
          const SizedBox(height: SaberSpacing.lg),
          _JudulKelompok(judul: 'Minggu ini'),
          ...minggu.map((Notifikasi n) => _BarisNotifikasi(notifikasi: n)),
        ],
        if (lama.isNotEmpty) ...[
          const SizedBox(height: SaberSpacing.lg),
          _JudulKelompok(judul: 'Lebih lama'),
          ...lama.map((Notifikasi n) => _BarisNotifikasi(notifikasi: n)),
        ],
      ],
    );
  }
}

/// Judul kelompok notifikasi.
class _JudulKelompok extends StatelessWidget {
  const _JudulKelompok({required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SaberSpacing.sm),
      child: Text(
        judul,
        style: SaberTypography.titleMd.copyWith(
          fontWeight: FontWeight.w600,
          color: SaberColors.textPrimary,
        ),
      ),
    );
  }
}

/// Satu baris notifikasi.
class _BarisNotifikasi extends StatelessWidget {
  const _BarisNotifikasi({required this.notifikasi});

  final Notifikasi notifikasi;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: SaberSpacing.md),
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Icon(_ikon, size: 20, color: SaberColors.primaryDark),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifikasi.judul,
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                Text(
                  notifikasi.pesan,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                Row(
                  children: [
                    Text(
                      formatWaktuRelatif(notifikasi.waktu),
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textSecondary,
                      ),
                    ),
                    if (notifikasi.badge != null) ...[
                      const SizedBox(width: SaberSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SaberColors.primaryTint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          notifikasi.badge!,
                          style: SaberTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SaberColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!notifikasi.dibaca)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: SaberColors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  IconData get _ikon => switch (notifikasi.jenis) {
        NotifikasiJenis.laporan => Icons.description_outlined,
        NotifikasiJenis.poin => Icons.stars_outlined,
        NotifikasiJenis.petugas => Icons.assignment_turned_in_outlined,
        NotifikasiJenis.peringkat => Icons.leaderboard_outlined,
      };
}
