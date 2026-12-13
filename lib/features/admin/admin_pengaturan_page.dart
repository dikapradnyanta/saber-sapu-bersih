import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/repository_scope.dart';
import 'admin_widgets.dart';

/// Pengaturan panel admin: aturan SLA, validasi lapangan, profil admin, dan
/// zona berbahaya.
///
/// Sesuai desain Stitch "Pengaturan Admin".
class AdminPengaturanPage extends StatefulWidget {
  const AdminPengaturanPage({super.key});

  @override
  State<AdminPengaturanPage> createState() => _AdminPengaturanPageState();
}

class _AdminPengaturanPageState extends State<AdminPengaturanPage> {
  String _batasSla = '48 Jam (Standar Kota)';
  String _pengingat = '24 Jam Sebelum Batas';
  bool _eskalasiOtomatis = true;
  bool _wajibFoto = true;
  bool _validasiRadius = true;

  @override
  Widget build(BuildContext context) {
    final dynamic pengguna = SaberScope.of(context).penggunaSaatIni;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminPageHeader(
          judul: 'Pengaturan',
          deskripsi: 'Atur batas eskalasi SLA, aturan validasi lapangan, dan akun admin.',
          aksi: [
            AdminPrimaryButton(
              label: 'Simpan Perubahan',
              ikon: Icons.check,
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengaturan tersimpan di perangkat ini.')),
              ),
            ),
          ],
        ),
        const SizedBox(height: SaberSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final Widget kiri = Column(
              children: [
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Aturan SLA & Eskalasi',
                        style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                      _Pilihan(
                        label: 'Batas Waktu Eskalasi',
                        nilai: _batasSla,
                        opsi: const ['48 Jam (Standar Kota)', '24 Jam (Prioritas Tinggi)', '72 Jam'],
                        onUbah: (String v) => setState(() => _batasSla = v),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      _Pilihan(
                        label: 'Pengingat Petugas',
                        nilai: _pengingat,
                        opsi: const ['24 Jam Sebelum Batas', '12 Jam Sebelum Batas'],
                        onUbah: (String v) => setState(() => _pengingat = v),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      _Saklar(
                        judul: 'Eskalasi otomatis ke Admin',
                        deskripsi: 'Tandai laporan merah jika belum diangkut lewat batas SLA',
                        nilai: _eskalasiOtomatis,
                        onUbah: (bool v) => setState(() => _eskalasiOtomatis = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SaberSpacing.lg),
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Validasi Lapangan Petugas',
                        style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      _Saklar(
                        judul: 'Wajibkan foto sebelum & sesudah',
                        deskripsi:
                            'Petugas harus mengunggah bukti lokasi bersih sebelum menuntaskan tugas',
                        nilai: _wajibFoto,
                        onUbah: (bool v) => setState(() => _wajibFoto = v),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      _Saklar(
                        judul: 'Validasi radius GPS (100 meter)',
                        deskripsi:
                            'Pastikan petugas berada di sekitar titik laporan saat mengubah status',
                        nilai: _validasiRadius,
                        onUbah: (bool v) => setState(() => _validasiRadius = v),
                      ),
                    ],
                  ),
                ),
              ],
            );
            final Widget kanan = Column(
              children: [
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AdminAvatar(nama: pengguna?.nama ?? 'Admin', radius: 26),
                          const SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pengguna?.nama ?? 'Admin DLHK',
                                  style: SaberTypography.titleLg.copyWith(
                                    color: SaberColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Super Admin · DLHK Denpasar',
                                  style: SaberTypography.labelSm.copyWith(
                                    color: SaberColors.textVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                      Text(
                        'Email Terdaftar',
                        style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                      ),
                      Text(
                        pengguna?.id ?? 'admin@saber.id',
                        style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: AdminOutlineButton(
                          label: 'Ubah Kata Sandi',
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SaberSpacing.lg),
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Zona Berbahaya',
                        style: SaberTypography.titleMd.copyWith(
                          color: SaberColors.statusTerlambat,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      Text(
                        'Cabut seluruh kode undangan kedaluwarsa dan bersihkan log '
                        'sementara sistem.',
                        style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: AdminOutlineButton(
                          label: 'Bersihkan Kode Kedaluwarsa',
                          warna: SaberColors.statusTerlambat,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            if (c.maxWidth < 1000) {
              return Column(
                children: [
                  kiri,
                  const SizedBox(height: SaberSpacing.lg),
                  kanan,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 8, child: kiri),
                const SizedBox(width: SaberSpacing.lg),
                Expanded(flex: 4, child: kanan),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Pilihan extends StatelessWidget {
  const _Pilihan({
    required this.label,
    required this.nilai,
    required this.opsi,
    required this.onUbah,
  });

  final String label;
  final String nilai;
  final List<String> opsi;
  final ValueChanged<String> onUbah;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: nilai,
          isExpanded: true,
          items: opsi
              .map((String o) => DropdownMenuItem<String>(value: o, child: Text(o)))
              .toList(),
          onChanged: (String? v) {
            if (v != null) onUbah(v);
          },
        ),
      ],
    );
  }
}

class _Saklar extends StatelessWidget {
  const _Saklar({
    required this.judul,
    required this.deskripsi,
    required this.nilai,
    required this.onUbah,
  });

  final String judul;
  final String deskripsi;
  final bool nilai;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary)),
              Text(
                deskripsi,
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
        ),
        Switch(value: nilai, onChanged: onUbah),
      ],
    );
  }
}
