import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import 'admin_widgets.dart';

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
          return const Center(child: CircularProgressIndicator());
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
                final Widget daftar = _DaftarPengajuan(
                  pengajuan: tampil,
                  terpilih: terpilih?.id,
                  onPilih: (String id) => setState(() => _terpilih = id),
                );
                final Widget detail = _DetailPengajuan(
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

class _DaftarPengajuan extends StatelessWidget {
  const _DaftarPengajuan({
    required this.pengajuan,
    required this.terpilih,
    required this.onPilih,
  });

  final List<PetugasApplication> pengajuan;
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (pengajuan.isEmpty)
            const Padding(
              padding: EdgeInsets.all(SaberSpacing.xl),
              child: Text('Tidak ada pengajuan pada tab ini.'),
            )
          else
            for (final PetugasApplication p in pengajuan)
              InkWell(
                onTap: () => onPilih(p.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: p.id == terpilih
                        ? SaberColors.primaryTint.withValues(alpha: 0.55)
                        : null,
                    border: const Border(
                      bottom: BorderSide(color: SaberColors.border),
                    ),
                  ),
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
                              '${p.instansi} · ${formatWaktuRelatif(p.dibuatPada)}',
                              style: SaberTypography.labelSm.copyWith(
                                color: SaberColors.textVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AdminChip(
                        label: pengajuanStatusLabels[p.status]!,
                        warna: switch (p.status) {
                          PengajuanStatus.menunggu => SaberColors.statusDiangkut,
                          PengajuanStatus.disetujui => SaberColors.statusSelesai,
                          PengajuanStatus.ditolak => SaberColors.statusDitolak,
                        },
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _DetailPengajuan extends StatelessWidget {
  const _DetailPengajuan({required this.pengajuan, required this.onRefresh});

  final PetugasApplication? pengajuan;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final PetugasApplication? p = pengajuan;
    if (p == null) {
      return const AdminCard(child: Text('Pilih pengajuan untuk melihat detailnya.'));
    }
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AdminAvatar(nama: p.namaLengkap, radius: 26),
              const SizedBox(width: SaberSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.namaLengkap,
                      style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                    ),
                    Text(
                      '${p.instansi} · ${nomorPengajuan(p.id)}',
                      style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          _Baris(label: 'Nomor WhatsApp', nilai: p.noHp),
          _Baris(label: 'Nomor Identitas', nilai: p.noIdentitas),
          _Baris(label: 'Instansi', nilai: p.instansi),
          _Baris(label: 'Alasan', nilai: p.alasan),
          if (p.catatanAdmin != null)
            _Baris(label: 'Catatan Admin', nilai: p.catatanAdmin!),
          const SizedBox(height: SaberSpacing.md),
          Row(
            children: [
              const Icon(Icons.folder_open_outlined, size: 18, color: SaberColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.dokumenUrl == null
                      ? 'Dokumen belum dilampirkan.'
                      : 'Dokumen pendaftar terlampir.',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          if (p.status == PengajuanStatus.menunggu) ...[
            Row(
              children: [
                Expanded(
                  child: AdminPrimaryButton(
                    label: 'Terima Pengajuan',
                    onPressed: () => _proses(context, PengajuanStatus.disetujui),
                  ),
                ),
                const SizedBox(width: SaberSpacing.sm),
                AdminOutlineButton(
                  label: 'Tolak',
                  warna: SaberColors.statusTerlambat,
                  onPressed: () => _proses(context, PengajuanStatus.ditolak),
                ),
              ],
            ),
          ] else
            AdminChip(
              label: pengajuanStatusLabels[p.status]!,
              warna: switch (p.status) {
                PengajuanStatus.menunggu => SaberColors.statusDiangkut,
                PengajuanStatus.disetujui => SaberColors.statusSelesai,
                PengajuanStatus.ditolak => SaberColors.statusDitolak,
              },
            ),
        ],
      ),
    );
  }

  Future<void> _proses(BuildContext context, PengajuanStatus status) async {
    final PetugasApplication p = pengajuan!;
    await SaberScope.of(context).prosesPengajuanPetugas(
      pengajuanId: p.id,
      status: status,
    );
    onRefresh();
  }
}

class _Baris extends StatelessWidget {
  const _Baris({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
