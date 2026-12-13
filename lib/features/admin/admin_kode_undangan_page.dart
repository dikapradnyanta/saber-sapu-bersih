import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';

/// Kode undangan petugas: generator di kiri, daftar kode di kanan.
///
/// Sesuai desain Stitch "Kode Undangan Admin".
class AdminKodeUndanganPage extends StatefulWidget {
  const AdminKodeUndanganPage({super.key});

  @override
  State<AdminKodeUndanganPage> createState() => _AdminKodeUndanganPageState();
}

class _AdminKodeUndanganPageState extends State<AdminKodeUndanganPage> {
  late Future<List<InviteCode>> _kode = _muat();
  String _wilayah = boroughDenpasar.first;
  int _kuota = 5;
  int _masaHari = 7;
  bool _membuat = false;

  Future<List<InviteCode>> _muat() => SaberScope.of(context).daftarKodeUndangan();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<InviteCode>>(
      future: _kode,
      builder: (BuildContext context, AsyncSnapshot<List<InviteCode>> snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final List<InviteCode> kode = snapshot.data!;
        final int aktif = kode.where((InviteCode k) => k.bisaDipakai(DateTime.now())).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Kode Undangan',
              deskripsi: 'Buat kode akses pendaftaran untuk petugas baru per pos wilayah.',
              aksi: [
                AdminPrimaryButton(
                  label: 'Buat Kode Baru',
                  ikon: Icons.add,
                  onPressed: _membuat ? null : _terbitkan,
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget generator = _Generator(
                  wilayah: _wilayah,
                  kuota: _kuota,
                  masaHari: _masaHari,
                  onWilayah: (String v) => setState(() => _wilayah = v),
                  onKuota: (int v) => setState(() => _kuota = v),
                  onMasa: (int v) => setState(() => _masaHari = v),
                );
                final Widget tabel = _DaftarKode(
                  kode: kode,
                  onRefresh: () => setState(() => _kode = _muat()),
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      generator,
                      const SizedBox(height: SaberSpacing.lg),
                      tabel,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: generator),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 8, child: tabel),
                  ],
                );
              },
            ),
            const SizedBox(height: SaberSpacing.lg),
            Text(
              '$aktif kode aktif dari ${kode.length} kode.',
              style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
            ),
          ],
        );
      },
    );
  }

  Future<void> _terbitkan() async {
    setState(() => _membuat = true);
    final String kode = await SaberScope.of(context).buatKodeUndangan(
      masaBerlaku: Duration(days: _masaHari),
      wilayah: _wilayah,
      kuota: _kuota,
    );
    if (!mounted) return;
    setState(() => _membuat = false);
    setState(() => _kode = _muat());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode $kode berhasil diterbitkan.')),
    );
  }
}

class _Generator extends StatelessWidget {
  const _Generator({
    required this.wilayah,
    required this.kuota,
    required this.masaHari,
    required this.onWilayah,
    required this.onKuota,
    required this.onMasa,
  });

  final String wilayah;
  final int kuota;
  final int masaHari;
  final ValueChanged<String> onWilayah;
  final ValueChanged<int> onKuota;
  final ValueChanged<int> onMasa;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Generator Kode',
            style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Wilayah Penugasan',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: wilayah,
            isExpanded: true,
            items: boroughDenpasar
                .map((String b) => DropdownMenuItem<String>(value: b, child: Text(b)))
                .toList(),
            onChanged: (String? v) {
              if (v != null) onWilayah(v);
            },
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Kuota Penggunaan',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: SaberSpacing.sm,
            children: [
              for (final int q in [1, 5, 10, 25])
                ChoiceChip(
                  label: Text('$q'),
                  selected: kuota == q,
                  onSelected: (_) => onKuota(q),
                ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Masa Berlaku',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: SaberSpacing.sm,
            children: [
              for (final int h in [7, 30])
                ChoiceChip(
                  label: Text('$h Hari'),
                  selected: masaHari == h,
                  onSelected: (_) => onMasa(h),
                ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: SaberColors.textVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Setiap petugas yang mendaftar memakai kode ini tetap melewati '
                  'verifikasi KTP oleh Admin.',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DaftarKode extends StatelessWidget {
  const _DaftarKode({required this.kode, required this.onRefresh});

  final List<InviteCode> kode;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AdminTableHead(
            judul: ['Kode', 'Wilayah', 'Kuota', 'Kedaluwarsa', 'Status', 'Aksi'],
          ),
          if (kode.isEmpty)
            const Padding(
              padding: EdgeInsets.all(SaberSpacing.xl),
              child: Text('Belum ada kode undangan.'),
            )
          else
            for (final InviteCode k in kode)
              AdminTableRow(
                sel: false,
                judul: Text(
                  k.kode,
                  style: SaberTypography.monoMd.copyWith(color: SaberColors.textPrimary),
                ),
                kolom: [
                  Text(
                    k.wilayah ?? '-',
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  Text(
                    '${k.terpakai}/${k.kuota}',
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  Text(
                    formatTanggalJam(k.kedaluwarsaPada),
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  AdminChip(
                    label: _labelStatus(k),
                    warna: _warnaStatus(k),
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      AdminOutlineButton(
                        label: 'Salin',
                        onPressed: () => _salin(context, k),
                      ),
                      if (k.status == KodeStatus.aktif)
                        AdminOutlineButton(
                          label: 'Cabut',
                          warna: SaberColors.statusTerlambat,
                          onPressed: () => _ubahStatus(context, k, KodeStatus.dicabut),
                        )
                      else if (k.sisaKuota == 0)
                        AdminOutlineButton(
                          label: 'Arsipkan',
                          onPressed: () => _ubahStatus(context, k, KodeStatus.arsip),
                        ),
                      AdminOutlineButton(
                        label: 'Hapus',
                        warna: SaberColors.statusTerlambat,
                        onPressed: () => _hapus(context, k),
                      ),
                    ],
                  ),
                ],
              ),
        ],
      ),
    );
  }

  static String _labelStatus(InviteCode k) {
    if (k.status == KodeStatus.dicabut) return 'Dicabut';
    if (k.status == KodeStatus.arsip) return 'Diarsipkan';
    if (!k.kedaluwarsaPada.isAfter(DateTime.now())) return 'Kedaluwarsa';
    if (k.sisaKuota == 0) return 'Penuh';
    return 'Aktif';
  }

  static Color _warnaStatus(InviteCode k) {
    if (k.status == KodeStatus.dicabut) return SaberColors.statusDitolak;
    if (k.status == KodeStatus.arsip) return SaberColors.textVariant;
    if (!k.kedaluwarsaPada.isAfter(DateTime.now())) return SaberColors.statusTerlambat;
    if (k.sisaKuota == 0) return SaberColors.statusDiangkut;
    return SaberColors.statusSelesai;
  }

  Future<void> _salin(BuildContext context, InviteCode k) async {
    await Clipboard.setData(ClipboardData(text: k.kode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode ${k.kode} disalin.')),
    );
  }

  Future<void> _ubahStatus(
    BuildContext context,
    InviteCode k,
    KodeStatus status,
  ) async {
    await SaberScope.of(context).setStatusKodeUndangan(kode: k.kode, status: status);
    onRefresh();
  }

  Future<void> _hapus(BuildContext context, InviteCode k) async {
    await SaberScope.of(context).hapusKodeUndangan(k.kode);
    onRefresh();
  }
}
