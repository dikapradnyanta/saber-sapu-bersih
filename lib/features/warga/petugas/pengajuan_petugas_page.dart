import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Tab di layar aktivasi petugas.
enum AktivasiTab { kode, formulir }

/// Layar aktivasi petugas (T30 dan T31).
///
/// Satu layar punya dua tab sesuai desain Stitch: kode undangan dari
/// koordinator, atau formulir yang diverifikasi admin.
class AktivasiPetugasPage extends StatefulWidget {
  const AktivasiPetugasPage({super.key, this.tabAwal = AktivasiTab.kode});

  final AktivasiTab tabAwal;

  @override
  State<AktivasiPetugasPage> createState() => _AktivasiPetugasPageState();
}

class _AktivasiPetugasPageState extends State<AktivasiPetugasPage> {
  late AktivasiTab _tab = widget.tabAwal;

  final TextEditingController _kode = TextEditingController();

  final TextEditingController _nama = TextEditingController();
  final TextEditingController _instansi = TextEditingController();
  final TextEditingController _noHp = TextEditingController();
  final TextEditingController _noIdentitas = TextEditingController();
  final TextEditingController _catatan = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _dokumen;
  bool _memproses = false;

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _instansi.dispose();
    _noHp.dispose();
    _noIdentitas.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _verifikasiKode() async {
    if (_memproses) return;

    final String kode = _kode.text.trim();
    if (kode.length < 4) {
      _pesan('Masukkan kode undangan lengkap.');
      return;
    }

    setState(() => _memproses = true);
    final SaberRepository repo = SaberScope.of(context);
    final bool sah = await repo.pakaiKodeUndangan(
      kode: kode,
      userId: repo.idPengguna,
    );
    if (!mounted) return;
    setState(() => _memproses = false);

    if (!sah) {
      _pesan('Kode tidak dikenal, sudah dipakai, atau sudah kedaluwarsa.');
      return;
    }

    _pesan('Peran petugas aktif. Selamat datang di Saber.');
    Navigator.of(context).pushReplacementNamed('/warga');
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
    if (_noIdentitas.text.trim().isEmpty) return 'ID pegawai wajib diisi';
    if (_catatan.text.trim().isEmpty) return 'Wilayah tugas wajib diisi';
    return null;
  }

  Future<void> _kirimFormulir() async {
    if (_memproses) return;

    final String? galat = _validasi();
    if (galat != null) {
      _pesan(galat);
      return;
    }

    setState(() => _memproses = true);
    final SaberRepository repo = SaberScope.of(context);
    try {
      await repo.ajukanPetugas(
        userId: repo.idPengguna,
        namaLengkap: _nama.text.trim(),
        instansi: _instansi.text.trim(),
        noHp: _noHp.text.trim(),
        noIdentitas: _noIdentitas.text.trim(),
        alasan: _catatan.text.trim(),
        dokumenUrl: _dokumen?.path,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/status-verifikasi');
    } catch (_) {
      if (mounted) _pesan('Pengajuan gagal dikirim. Coba lagi.');
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Aktivasi Petugas',
            subjudul: 'Masuk via kode undangan atau formulir verifikasi',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.lg,
              SaberSpacing.pageMargin,
              SaberSpacing.sm,
            ),
            child: _SwitcherAktivasi(
              tab: _tab,
              onUbah: (AktivasiTab tab) => setState(() => _tab = tab),
            ),
          ),
          Expanded(
            child: _tab == AktivasiTab.kode ? _buildKode() : _buildFormulir(),
          ),
        ],
      ),
    );
  }

  Widget _buildKode() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
        SaberSpacing.pageMargin,
        SaberSpacing.xl,
      ),
      children: [
        Text(
          'Masukkan kode undangan',
          style: SaberTypography.headlineLg.copyWith(color: SaberColors.textPrimary),
        ),
        const SizedBox(height: SaberSpacing.sm),
        Text(
          'Dapatkan kode sekali pakai dari koordinator DLHK untuk langsung aktif '
          'tanpa menunggu verifikasi manual.',
          style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
        ),
        const SizedBox(height: SaberSpacing.md),
        Text(
          'Berlaku 7 hari sejak diterbitkan dan hanya untuk 1 akun.',
          style: SaberTypography.labelSm.copyWith(color: SaberColors.secondary),
        ),
        const SizedBox(height: SaberSpacing.xl),
        TextField(
          controller: _kode,
          maxLength: 8,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          style: SaberTypography.monoMd.copyWith(
            fontSize: 22,
            color: SaberColors.textPrimary,
            letterSpacing: 6,
          ),
          decoration: InputDecoration(
            hintText: 'SB2026',
            hintStyle: SaberTypography.monoMd.copyWith(
              fontSize: 22,
              color: SaberColors.textSecondary,
              letterSpacing: 6,
            ),
            counterText: '',
            filled: true,
            fillColor: SaberColors.surfaceContainer,
          ),
        ),
        const SizedBox(height: SaberSpacing.xl),
        SaberPrimaryButton(
          label: 'Gunakan kode undangan',
          onPressed: _memproses ? null : _verifikasiKode,
        ),
        const SizedBox(height: SaberSpacing.md),
        Text(
          'Belum punya kode? Pilih tab Ajukan Formulir di atas.',
          textAlign: TextAlign.center,
          style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
        ),
      ],
    );
  }

  Widget _buildFormulir() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.lg,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            children: [
              _FieldForm(
                label: 'Nama Lengkap',
                hint: 'Nama sesuai dokumen resmi',
                controller: _nama,
              ),
              const SizedBox(height: SaberSpacing.lg),
              _FieldForm(
                label: 'Instansi / Unit Kerja',
                hint: 'Contoh: DLHK Denpasar Selatan',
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
                label: 'ID Pegawai',
                hint: 'Nomor KTP atau NIP',
                controller: _noIdentitas,
              ),
              const SizedBox(height: SaberSpacing.lg),
              _KotakDokumen(dokumen: _dokumen, onAmbil: _ambilDokumen),
              const SizedBox(height: SaberSpacing.lg),
              _FieldForm(
                label: 'Wilayah Tugas & Catatan',
                hint: 'Petugas lapangan pos Sanur & Renon.',
                controller: _catatan,
                maxLines: 3,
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
            label: 'Ajukan sebagai petugas',
            onPressed: _memproses ? null : _kirimFormulir,
          ),
        ),
      ],
    );
  }
}

/// Pengalih tab Kode Undangan dan Ajukan Formulir.
class _SwitcherAktivasi extends StatelessWidget {
  const _SwitcherAktivasi({required this.tab, required this.onUbah});

  final AktivasiTab tab;
  final ValueChanged<AktivasiTab> onUbah;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        children: [
          _TombolTab(
            label: 'Kode Undangan',
            aktif: tab == AktivasiTab.kode,
            onTap: () => onUbah(AktivasiTab.kode),
          ),
          _TombolTab(
            label: 'Ajukan Formulir',
            aktif: tab == AktivasiTab.formulir,
            onTap: () => onUbah(AktivasiTab.formulir),
          ),
        ],
      ),
    );
  }
}

class _TombolTab extends StatelessWidget {
  const _TombolTab({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? SaberColors.primaryDark : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: aktif ? SaberColors.onPrimary : SaberColors.textVariant,
            ),
          ),
        ),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Surat Tugas / KTP',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textVariant,
              ),
            ),
            Text(
              'Wajib',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.secondary,
              ),
            ),
          ],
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
                        dokumen == null ? 'Unggah foto dokumen' : 'Ganti dokumen',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      Text(
                        'JPG atau PNG, maks. 5 MB',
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
