import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/widgets.dart';

/// Layar Bukti Selesai Petugas sesuai desain Stitch `Bukti Selesai Petugas`.
///
/// Membandingkan foto sebelum (warga) dan foto sesudah (petugas), menampilkan
/// verifikasi koordinat lokasi, catatan penanganan, dan tombol menyelesaikan
/// tugas menjadi [ReportStatus.selesai].
class BuktiSelesaiPetugasPage extends StatefulWidget {
  const BuktiSelesaiPetugasPage({
    super.key,
    required this.laporan,
    this.catatanAwal = '',
  });

  final Report laporan;
  final String catatanAwal;

  @override
  State<BuktiSelesaiPetugasPage> createState() =>
      _BuktiSelesaiPetugasPageState();
}

class _BuktiSelesaiPetugasPageState extends State<BuktiSelesaiPetugasPage> {
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _catatanController = TextEditingController(
    text: widget.catatanAwal,
  );

  Uint8List? _fotoSesudahBytes;
  bool _sedangMenyimpan = false;

  bool get _adaPerubahan =>
      _fotoSesudahBytes != null ||
      _catatanController.text.trim() != widget.catatanAwal.trim();

  @override
  void initState() {
    super.initState();
    _catatanController.addListener(_saatTeksBerubah);
  }

  void _saatTeksBerubah() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _catatanController.removeListener(_saatTeksBerubah);
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _cobaTutup() async {
    if (_sedangMenyimpan) return;
    if (!_adaPerubahan) {
      Navigator.of(context).pop();
      return;
    }

    final bool? buang = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: Text(
          'Foto atau catatan yang sudah diisi belum disimpan.',
          style: SaberTypography.bodyMd.copyWith(
            color: SaberColors.textVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut mengisi'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: SaberColors.statusTerlambat,
              minimumSize: const Size(96, 40),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );

    if (buang == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: sumber,
        imageQuality: 80,
        maxWidth: 1280,
      );
      if (file == null || !mounted) return;
      final Uint8List bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _fotoSesudahBytes = bytes);
    } on Exception {
      if (!mounted) return;
      _tampilkanPesan('Tidak dapat mengakses kamera atau galeri.', error: true);
    }
  }

  void _pilihSumberFoto() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SaberColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SaberRadius.lg)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(SaberSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Ambil Foto dari Kamera'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _ambilFoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _ambilFoto(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selesaikanTugas() async {
    final SaberRepository repo = SaberScope.of(context);
    setState(() => _sedangMenyimpan = true);

    try {
      final String catatan = _catatanController.text.trim();
      final Report terbaru = await repo.ubahStatus(
        widget.laporan.id,
        ReportStatus.selesai,
        catatan: catatan.isEmpty ? null : catatan,
        fotoBuktiBytes: _fotoSesudahBytes,
      );
      if (!mounted) return;
      Navigator.of(context).pop(terbaru);
    } on Exception {
      if (!mounted) return;
      setState(() => _sedangMenyimpan = false);
      _tampilkanPesan(
        'Gagal menandai tugas selesai. Periksa koneksi lalu coba lagi.',
        error: true,
        aksi: SnackBarAction(
          label: 'Coba lagi',
          textColor: SaberColors.onPrimary,
          onPressed: _selesaikanTugas,
        ),
      );
    }
  }

  void _tampilkanPesan(
    String pesan, {
    bool error = false,
    SnackBarAction? aksi,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? SaberColors.statusTerlambat : SaberColors.primaryDark,
        action: aksi,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String alamat = widget.laporan.alamat?.trim().isNotEmpty == true
        ? widget.laporan.alamat!
        : 'Lokasi Laporan';
    final String koordinat =
        '${widget.laporan.lat.toStringAsFixed(4)}, ${widget.laporan.lon.toStringAsFixed(4)}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _cobaTutup();
        }
      },
      child: SaberScaffold(
        backgroundColor: SaberColors.surface,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.sm,
              SaberSpacing.pageMargin,
              SaberSpacing.lg,
            ),
            child: FilledButton.icon(
              onPressed: _sedangMenyimpan ? null : _selesaikanTugas,
              icon: _sedangMemprosesIcon(),
              label: Text(
                _sedangMenyimpan ? 'Menyimpan...' : 'Tandai tugas selesai',
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            SaberPageHeader(
              judul: 'Selesaikan Tugas',
              subjudul: 'Laporan ${nomorTiket(widget.laporan.id)} · $alamat',
              leading: SaberHeaderIconButton(
                ikon: Icons.chevron_left,
                onPressed: _cobaTutup,
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Foto Sebelum & Sesudah',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Wajib',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SaberSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _KartuFotoSebelum(fotoUrl: widget.laporan.fotoUrl),
                    ),
                    const SizedBox(width: SaberSpacing.sm),
                    Expanded(
                      child: _KartuFotoSesudah(
                        bytes: _fotoSesudahBytes,
                        onTap: _pilihSumberFoto,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SaberSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(SaberSpacing.lg),
                  decoration: BoxDecoration(
                    color: SaberColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(SaberRadius.lg),
                    border: Border.all(color: SaberColors.primaryTint),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.my_location,
                        size: 22,
                        color: SaberColors.primaryDark,
                      ),
                      const SizedBox(width: SaberSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lokasi sesuai titik laporan',
                              style: SaberTypography.titleMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: SaberColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              koordinat,
                              style: SaberTypography.monoMd.copyWith(
                                color: SaberColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SaberSpacing.xl),
                Text(
                  'Catatan Penanganan',
                  style: SaberTypography.labelLg.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                TextField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        'Contoh: Seluruh tumpukan sudah diangkut bersih ke TPA...',
                    filled: true,
                    fillColor: SaberColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SaberRadius.lg),
                      borderSide: const BorderSide(color: SaberColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _sedangMemprosesIcon() {
    if (_sedangMenyimpan) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: SaberColors.onPrimary,
        ),
      );
    }
    return const Icon(Icons.task_alt, size: 20);
  }
}

class _KartuFotoSebelum extends StatelessWidget {
  const _KartuFotoSebelum({required this.fotoUrl});

  final String? fotoUrl;

  @override
  Widget build(BuildContext context) {
    final String? url = fotoUrl?.trim();
    return Column(
      children: [
        Container(
          height: 144,
          width: double.infinity,
          decoration: BoxDecoration(
            color: SaberColors.surfaceContainer,
            borderRadius: BorderRadius.circular(SaberRadius.lg),
            border: Border.all(color: SaberColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: url != null && url.isNotEmpty
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: SaberPhotoPlaceholder(size: 64),
                  ),
                )
              : const Center(child: SaberPhotoPlaceholder(size: 64)),
        ),
        const SizedBox(height: SaberSpacing.xs),
        Text(
          'Sebelum (Warga)',
          style: SaberTypography.labelSm.copyWith(
            color: SaberColors.textVariant,
          ),
        ),
      ],
    );
  }
}

class _KartuFotoSesudah extends StatelessWidget {
  const _KartuFotoSesudah({required this.bytes, required this.onTap});

  final Uint8List? bytes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          child: Container(
            height: 144,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SaberColors.surfaceContainer,
              borderRadius: BorderRadius.circular(SaberRadius.lg),
              border: Border.all(color: SaberColors.primary),
            ),
            clipBehavior: Clip.antiAlias,
            child: bytes != null
                ? Image.memory(bytes!, fit: BoxFit.cover)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        size: 28,
                        color: SaberColors.primaryDark,
                      ),
                      const SizedBox(height: SaberSpacing.xs),
                      Text(
                        'Ambil foto sesudah',
                        textAlign: TextAlign.center,
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: SaberSpacing.xs),
        Text(
          'Sesudah (Petugas)',
          style: SaberTypography.labelSm.copyWith(
            color: SaberColors.textVariant,
          ),
        ),
      ],
    );
  }
}
