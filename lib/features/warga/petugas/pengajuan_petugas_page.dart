import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Formulir pengajuan sebagai petugas (T31).
///
/// Isi formulir mengikuti kebutuhan verifikasi admin: nama lengkap,
/// instansi, nomor HP, nomor identitas, dokumen, dan alasan pengajuan.
class PengajuanPetugasPage extends StatefulWidget {
  const PengajuanPetugasPage({super.key});

  @override
  State<PengajuanPetugasPage> createState() => _PengajuanPetugasPageState();
}

class _PengajuanPetugasPageState extends State<PengajuanPetugasPage> {
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _instansi = TextEditingController();
  final TextEditingController _noHp = TextEditingController();
  final TextEditingController _noIdentitas = TextEditingController();
  final TextEditingController _alasan = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _dokumen;
  bool _mengirim = false;

  @override
  void dispose() {
    _nama.dispose();
    _instansi.dispose();
    _noHp.dispose();
    _noIdentitas.dispose();
    _alasan.dispose();
    super.dispose();
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _ambilDokumen() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) setState(() => _dokumen = file);
  }

  /// Cek isian wajib. Balikin pesan pertama yang kosong.
  String? _validasi() {
    if (_nama.text.trim().isEmpty) return 'Nama lengkap wajib diisi';
    if (_instansi.text.trim().isEmpty) return 'Instansi atau unit kerja wajib diisi';
    if (_noHp.text.trim().isEmpty) return 'Nomor HP wajib diisi';
    if (_noIdentitas.text.trim().isEmpty) return 'Nomor identitas pegawai wajib diisi';
    if (_alasan.text.trim().isEmpty) return 'Alasan pengajuan wajib diisi';
    return null;
  }

  Future<void> _kirim() async {
    if (_mengirim) return;

    final String? galat = _validasi();
    if (galat != null) {
      _pesan(galat);
      return;
    }

    setState(() => _mengirim = true);
    final SaberRepository repo = SaberScope.of(context);
    try {
      await repo.ajukanPetugas(
        userId: 'warga-1',
        namaLengkap: _nama.text.trim(),
        instansi: _instansi.text.trim(),
        noHp: _noHp.text.trim(),
        noIdentitas: _noIdentitas.text.trim(),
        alasan: _alasan.text.trim(),
        dokumenUrl: _dokumen?.path,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/status-verifikasi');
    } catch (_) {
      if (mounted) _pesan('Pengajuan gagal dikirim. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Ajukan sebagai Petugas',
            subjudul: 'Data diverifikasi oleh admin',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              children: [
                _FieldForm(
                  label: 'Nama lengkap',
                  hint: 'Nama sesuai dokumen resmi',
                  controller: _nama,
                ),
                const SizedBox(height: SaberSpacing.lg),
                _FieldForm(
                  label: 'Instansi atau unit kerja',
                  hint: 'Contoh: Dinas Kebersihan Denpasar',
                  controller: _instansi,
                ),
                const SizedBox(height: SaberSpacing.lg),
                _FieldForm(
                  label: 'Nomor HP',
                  hint: '081234567890',
                  controller: _noHp,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: SaberSpacing.lg),
                _FieldForm(
                  label: 'Nomor identitas pegawai',
                  hint: 'Nomor KTP atau NIP',
                  controller: _noIdentitas,
                ),
                const SizedBox(height: SaberSpacing.lg),
                _KotakDokumen(dokumen: _dokumen, onAmbil: _ambilDokumen),
                const SizedBox(height: SaberSpacing.lg),
                _FieldForm(
                  label: 'Alasan pengajuan',
                  hint: 'Jelaskan kegiatan petugas yang pernah dilakukan',
                  controller: _alasan,
                  maxLines: 4,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.sm,
              SaberSpacing.pageMargin,
              SaberSpacing.lg,
            ),
            child: SaberPrimaryButton(
              label: 'Kirim Pengajuan',
              onPressed: _mengirim ? null : _kirim,
            ),
          ),
        ],
      ),
    );
  }
}

/// Field formulir bertumpuk dengan label kecil di atas.
class _FieldForm extends StatelessWidget {
  const _FieldForm({
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textVariant,
          ),
        ),
        const SizedBox(height: SaberSpacing.sm),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SaberTypography.bodyMd.copyWith(
              color: SaberColors.textSecondary,
            ),
            filled: true,
            fillColor: SaberColors.surfaceContainer,
          ),
        ),
      ],
    );
  }
}

/// Kotak unggah surat tugas atau kartu identitas.
class _KotakDokumen extends StatelessWidget {
  const _KotakDokumen({required this.dokumen, required this.onAmbil});

  final XFile? dokumen;
  final VoidCallback onAmbil;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Surat tugas atau kartu identitas',
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textVariant,
          ),
        ),
        const SizedBox(height: SaberSpacing.sm),
        GestureDetector(
          onTap: onAmbil,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(SaberSpacing.lg),
            decoration: BoxDecoration(
              color: SaberColors.surface,
              borderRadius: BorderRadius.circular(SaberRadius.lg),
              border: Border.all(color: SaberColors.border),
            ),
            child: Row(
              children: [
                const SaberPhotoPlaceholder(
                  size: 56,
                  assetPath: 'assets/img/saber_svc_report.svg',
                ),
                const SizedBox(width: SaberSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dokumen == null ? 'Unggah dokumen' : 'Ganti dokumen',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Foto surat tugas atau kartu identitas',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.upload_file,
                  size: 20,
                  color: SaberColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
