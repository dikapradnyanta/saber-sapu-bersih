import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'admin_buttons.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Panel detail laporan di halaman laporan masuk.
class LaporanMasukInspector extends StatefulWidget {
  const LaporanMasukInspector({
    super.key,
    required this.laporan,
    required this.onRefresh,
  });

  final Report? laporan;
  final VoidCallback onRefresh;

  @override
  State<LaporanMasukInspector> createState() => _LaporanMasukInspectorState();
}

class _LaporanMasukInspectorState extends State<LaporanMasukInspector> {
  String? _petugasTerpilih;
  bool _mengirim = false;

  @override
  Widget build(BuildContext context) {
    final Report? r = widget.laporan;
    if (r == null) {
      return const AdminCard(
        child: Text('Pilih satu laporan untuk melihat detailnya.'),
      );
    }
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.alamat ?? r.keterangan,
                  style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              AdminChip(
                label: statusLabel(r.status),
                warna: statusColor(r.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${nomorTiket(r.id)} · ${formatTanggalJam(r.dibuatPada)}',
            style: SaberTypography.monoMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.lg),
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SaberColors.surfaceContainer,
              borderRadius: BorderRadius.circular(SaberRadius.sm),
              border: Border.all(color: SaberColors.border),
            ),
            child: Center(
              child: Icon(
                Icons.photo_camera_back_outlined,
                size: 36,
                color: SaberColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            r.keterangan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.lg),
          FutureBuilder<List<Profile>>(
            future: SaberScope.of(context).daftarProfil(),
            builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
              final List<Profile> petugas = (snapshot.data ?? const <Profile>[])
                  .where((Profile p) => p.role == UserRole.petugas)
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tugaskan Petugas Terdekat',
                    style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
                  ),
                  const SizedBox(height: SaberSpacing.sm),
                  DropdownButtonFormField<String>(
                    value: _petugasTerpilih,
                    isExpanded: true,
                    items: [
                      for (final Profile p in petugas)
                        DropdownMenuItem<String>(value: p.id, child: Text(p.nama)),
                    ],
                    onChanged: (String? v) => setState(() => _petugasTerpilih = v),
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AdminPrimaryButton(
                          label: 'Kirim Penugasan',
                          onPressed: _petugasTerpilih == null || _mengirim
                              ? null
                              : () => _kirim(),
                        ),
                      ),
                      const SizedBox(width: SaberSpacing.sm),
                      AdminOutlineButton(
                        label: 'Tolak',
                        warna: SaberColors.statusTerlambat,
                        onPressed: () => _ubahStatus(ReportStatus.ditolak),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _kirim() async {
    final Report r = widget.laporan!;
    setState(() => _mengirim = true);
    await SaberScope.of(context).tugaskanPetugas(
      laporanId: r.id,
      petugasId: _petugasTerpilih!,
    );
    if (!mounted) return;
    setState(() => _mengirim = false);
    widget.onRefresh();
  }

  Future<void> _ubahStatus(ReportStatus status) async {
    final Report r = widget.laporan!;
    try {
      await SaberScope.of(context).ubahStatus(r.id, status);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status tidak bisa diubah dari tahap ini.')),
      );
      return;
    }
    widget.onRefresh();
  }
}
