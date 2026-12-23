import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';
import 'admin_widgets.dart';
import 'widgets/admin_eskalasi_detail_titik.dart';
import 'widgets/admin_eskalasi_peta.dart';

/// Peta titik yang perlu eskalasi: laporan lewat SLA dan laporan diangkut.
///
/// Sesuai desain Stitch "Peta Eskalasi Admin".
class AdminEskalasiPage extends StatefulWidget {
  const AdminEskalasiPage({super.key});

  @override
  State<AdminEskalasiPage> createState() => _AdminEskalasiPageState();
}

class _AdminEskalasiPageState extends State<AdminEskalasiPage> {
  late final Future<List<Report>> _laporan = _muat();
  String _filter = 'Semua';

  Future<List<Report>> _muat() => SaberScope.of(context).daftarLaporan();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Report>>(
      future: _laporan,
      builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
        if (!snapshot.hasData) {
          return const SaberLoading();
        }
        final List<Report> semua = snapshot.data!;
        final DateTime now = DateTime.now();
        final List<Report> terlambat = semua
            .where((Report r) =>
                isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status))
            .toList();
        final List<Report> diangkut = semua
            .where((Report r) => r.status == ReportStatus.diangkut)
            .toList();
        final List<Report> tampil = switch (_filter) {
          'Terlambat' => terlambat,
          'Diangkut' => diangkut,
          _ => [...terlambat, ...diangkut],
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Peta Eskalasi',
              deskripsi: 'Pantau titik laporan terlambat (>48 jam) dan posisi armada petugas.',
              aksi: [
                Wrap(
                  spacing: SaberSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text('Semua (${terlambat.length + diangkut.length})'),
                      selected: _filter == 'Semua',
                      onSelected: (_) => setState(() => _filter = 'Semua'),
                    ),
                    ChoiceChip(
                      label: Text('Terlambat (${terlambat.length})'),
                      selected: _filter == 'Terlambat',
                      onSelected: (_) => setState(() => _filter = 'Terlambat'),
                    ),
                    ChoiceChip(
                      label: Text('Diangkut (${diangkut.length})'),
                      selected: _filter == 'Diangkut',
                      onSelected: (_) => setState(() => _filter = 'Diangkut'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget peta = EskalasiPeta(laporan: tampil);
                final Widget detail = EskalasiDetailTitik(
                  laporan: tampil.isEmpty ? null : tampil.first,
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      peta,
                      const SizedBox(height: SaberSpacing.lg),
                      detail,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 8, child: peta),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 4, child: detail),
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
