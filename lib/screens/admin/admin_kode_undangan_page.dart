import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';
import 'widgets/admin_kode_undangan_daftar.dart';
import 'widgets/admin_kode_undangan_generator.dart';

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
        if (snapshot.hasError) {
          return SaberErrorState(
            judul: 'Gagal memuat kode undangan',
            pesan: 'Periksa koneksi dan pastikan migrasi database terbaru sudah diterapkan.',
            onCobaLagi: () => setState(() => _kode = _muat()),
          );
        }
        if (!snapshot.hasData) {
          return const SaberLoading();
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
                final Widget generator = KodeUndanganGenerator(
                  wilayah: _wilayah,
                  kuota: _kuota,
                  masaHari: _masaHari,
                  onWilayah: (String v) => setState(() => _wilayah = v),
                  onKuota: (int v) => setState(() => _kuota = v),
                  onMasa: (int v) => setState(() => _masaHari = v),
                );
                final Widget tabel = KodeUndanganDaftar(
                  kode: kode,
                  aktif: aktif,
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
    try {
      final String kode = await SaberScope.of(context).buatKodeUndangan(
        masaBerlaku: Duration(days: _masaHari),
        wilayah: _wilayah,
        kuota: _kuota,
      );
      if (!mounted) return;
      setState(() => _kode = _muat());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kode $kode berhasil diterbitkan.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menerbitkan kode undangan. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _membuat = false);
    }
  }
}
