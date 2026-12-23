import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'aktivasi_tab.dart';
import 'widgets/field_form.dart';
import 'widgets/kotak_dokumen.dart';

export 'aktivasi_tab.dart';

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

    final SaberRepository repo = SaberScope.of(context);
    if (repo.penggunaSaatIni == null) {
      _pesan('Masuk atau daftar akun terlebih dahulu.');
      Navigator.of(context).pushReplacementNamed(
        SaberRoutes.login,
        arguments: SaberRoutes.aktivasiPetugas,
      );
      return;
    }

    setState(() => _memproses = true);
    bool sah = false;
    try {
      sah = await repo.pakaiKodeUndangan(
        kode: kode,
        userId: repo.idPengguna,
      );
    } on AuthException catch (e) {
      if (mounted) _pesan(e.pesan);
      return;
    } catch (_) {
      if (mounted) _pesan('Gagal memverifikasi kode. Coba lagi.');
      return;
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
    if (!mounted) return;

    if (!sah) {
      _pesan('Kode tidak valid, sudah penuh/dicabut, atau kedaluwarsa.');
      return;
    }

    _pesan('Peran petugas aktif. Selamat datang di SaBer.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      SaberRoutes.petugas,
      (Route<void> _) => false,
    );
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

    final SaberRepository repo = SaberScope.of(context);
    if (repo.penggunaSaatIni == null) {
      _pesan('Masuk atau daftar akun terlebih dahulu.');
      Navigator.of(context).pushReplacementNamed(
        SaberRoutes.login,
        arguments: SaberRoutes.aktivasiPetugas,
      );
      return;
    }

    setState(() => _memproses = true);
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
    return SaberScaffold(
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
            child: SaberPillTabs(
              children: [
                SaberPillTab(
                  label: 'Kode Undangan',
                  aktif: _tab == AktivasiTab.kode,
                  onTap: () => setState(() => _tab = AktivasiTab.kode),
                ),
                SaberPillTab(
                  label: 'Ajukan Formulir',
                  aktif: _tab == AktivasiTab.formulir,
                  onTap: () => setState(() => _tab = AktivasiTab.formulir),
                ),
              ],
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
          'Dapatkan kode undangan dari koordinator DLHK untuk langsung aktif '
          'tanpa menunggu verifikasi manual.',
          style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
        ),
        const SizedBox(height: SaberSpacing.md),
        Text(
          'Berlaku sesuai masa aktif dan kuota yang ditentukan admin.',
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
              FieldForm(
                label: 'Nama Lengkap',
                hint: 'Nama sesuai dokumen resmi',
                controller: _nama,
              ),
              const SizedBox(height: SaberSpacing.lg),
              FieldForm(
                label: 'Instansi / Unit Kerja',
                hint: 'Contoh: DLHK Denpasar Selatan',
                controller: _instansi,
              ),
              const SizedBox(height: SaberSpacing.lg),
              FieldForm(
                label: 'Nomor HP',
                hint: '081234567890',
                controller: _noHp,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: SaberSpacing.lg),
              FieldForm(
                label: 'ID Pegawai',
                hint: 'Nomor KTP atau NIP',
                controller: _noIdentitas,
              ),
              const SizedBox(height: SaberSpacing.lg),
              KotakDokumen(dokumen: _dokumen, onAmbil: _ambilDokumen),
              const SizedBox(height: SaberSpacing.lg),
              FieldForm(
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

