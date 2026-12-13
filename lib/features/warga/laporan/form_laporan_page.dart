import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/ai/deteksi_foto_ai.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';
import '../../../domain/ai_saran.dart';
import '../../../domain/duplicate.dart';
import 'laporan_terkirim_page.dart';
import 'pilih_titik_lokasi_page.dart';

/// Formulir pembuatan laporan sampah liar.
class FormLaporanPage extends StatefulWidget {
  const FormLaporanPage({super.key});

  @override
  State<FormLaporanPage> createState() => _FormLaporanPageState();
}

class _FormLaporanPageState extends State<FormLaporanPage> {
  /// Titik awal: pusat Kota Denpasar.
  static const LatLng _titikAwal = LatLng(-8.6894, 115.2281);

  final TextEditingController _keterangan = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _foto;
  SaranAi? _saran;
  LatLng _titik = _titikAwal;
  String _jenis = 'Rumah Tangga';
  bool _mengirim = false;

  static const List<String> _jenisSampah = [
    'Rumah Tangga',
    'Plastik & Kemasan',
    'Puing Bangunan',
    'Campuran Liar',
  ];

  @override
  void dispose() {
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto() async {
    final XFile? foto = await _picker.pickImage(source: ImageSource.camera);
    if (foto == null) return;

    setState(() => _foto = foto);
    // Saran AI dihitung di HP. Kalau deteksi gagal, laporan tetap dikirim.
    final SaranAi? saran = await deteksiFoto(foto.path);
    if (mounted) setState(() => _saran = saran);
  }

  Future<void> _pilihDiPeta() async {
    final LatLng? hasil = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => PilihTitikLokasiPage(awal: _titik),
      ),
    );
    if (hasil != null && mounted) setState(() => _titik = hasil);
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _kirim() async {
    if (_mengirim) return;
    setState(() => _mengirim = true);

    final SaberRepository repo = SaberScope.of(context);
    try {
      final Report laporan = await repo.kirimLaporan(
        pelaporId: repo.idPengguna,
        lat: _titik.latitude,
        lon: _titik.longitude,
        keterangan: _keterangan.text.trim().isEmpty
            ? '$_jenis di ${_titik.latitude.toStringAsFixed(4)}, ${_titik.longitude.toStringAsFixed(4)}'
            : _keterangan.text.trim(),
        // shortcut: alamat memakai koordinat karena belum ada layanan
        // geocoding. Upgrade kalau sudah ada pencarian alamat (Nominatim
        // atau Maps API).
        alamat: '${_titik.latitude.toStringAsFixed(4)}, ${_titik.longitude.toStringAsFixed(4)}',
        jenisSampah: _jenis,
        fotoUrl: _foto?.path,
        aiLabel: _saran == null ? null : verdictAiLabels[_saran!.verdict],
        aiSkor: _saran?.skor,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LaporanTerkirimPage(nomorTiket: nomorTiket(laporan.id)),
        ),
      );
    } on DuplicateReportException catch (e) {
      _pesan(
        'Laporan ini dianggap duplikat (${e.distanceMeters.toStringAsFixed(0)} meter '
        'dari laporan lain). Pilih titik lain atau tambahkan keterangan.',
      );
    } catch (_) {
      _pesan('Laporan gagal dikirim. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Buat Laporan',
            subjudul: 'Foto lokasi & kirim ke petugas',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Report>>(
              future: repo.daftarLaporan(),
              builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
                final List<Report> semua = snapshot.data ?? const <Report>[];
                final bool dekat = findDuplicate(
                  calon: LokasiLaporan(
                    lat: _titik.latitude,
                    lon: _titik.longitude,
                    dibuatPada: DateTime.now(),
                  ),
                  existing: semua.map(
                    (Report r) => LokasiLaporan(
                      lat: r.lat,
                      lon: r.lon,
                      dibuatPada: r.dibuatPada,
                    ),
                  ),
                  now: DateTime.now(),
                ) != null;

                return ListView(
                  padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                  children: [
                    _JudulBagian(
                      judul: 'Foto Tumpukan Sampah',
                      aksi: 'Wajib',
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    _KotakFoto(foto: _foto, saran: _saran, onAmbil: _ambilFoto),
                    const SizedBox(height: SaberSpacing.xl),
                    _JudulBagian(
                      judul: 'Titik Lokasi GPS',
                      aksi: 'Pilih di peta',
                      aksiWarna: SaberColors.primaryDark,
                      onAksi: _pilihDiPeta,
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    _KartuLokasi(
                      titik: _titik,
                      duplicate: dekat,
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    Text(
                      'Jenis Sampah',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: SaberSpacing.sm,
                      crossAxisSpacing: SaberSpacing.sm,
                      childAspectRatio: 2.6,
                      children: _jenisSampah
                          .map(
                            (String j) => _ChipJenis(
                              label: j,
                              aktif: j == _jenis,
                              onTap: () => setState(() => _jenis = j),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    Text(
                      'Catatan Lokasi',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    TextField(
                      controller: _keterangan,
                      maxLines: 4,
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Di pinggir selokan dekat tikungan gang...',
                        hintStyle:
                            SaberTypography.bodyMd.copyWith(color: SaberColors.textSecondary),
                        filled: true,
                        fillColor: SaberColors.surfaceContainer,
                      ),
                    ),
                  ],
                );
              },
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
              label: 'Kirim Laporan',
              onPressed: _mengirim ? null : _kirim,
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul seksi form dengan aksi di kanan.
class _JudulBagian extends StatelessWidget {
  const _JudulBagian({
    required this.judul,
    this.aksi,
    this.aksiWarna = SaberColors.textVariant,
    this.onAksi,
  });

  final String judul;
  final String? aksi;
  final Color aksiWarna;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          judul,
          style: SaberTypography.titleMd.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textPrimary,
          ),
        ),
        if (aksi != null)
          GestureDetector(
            onTap: onAksi,
            child: Text(
              aksi!,
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: aksiWarna,
              ),
            ),
          ),
      ],
    );
  }
}

/// Kotak ambil foto. Susunan horizontal seperti desain Stitch.
class _KotakFoto extends StatelessWidget {
  const _KotakFoto({
    required this.foto,
    required this.saran,
    required this.onAmbil,
  });

  final XFile? foto;
  final SaranAi? saran;
  final VoidCallback onAmbil;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAmbil,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(SaberSpacing.lg),
        decoration: BoxDecoration(
          color: SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          border: Border.all(color: SaberColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x0D1F2937), blurRadius: 14, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            SaberPhotoPlaceholder(size: 64),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foto == null ? 'Ambil atau pilih foto' : 'Ganti foto',
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.textPrimary,
                    ),
                  ),
                  Text(
                    saran == null
                        ? 'Pastikan tumpukan terlihat jelas'
                        : 'Saran AI: ${saran!.label} '
                            '(${verdictAiLabels[saran!.verdict]}, '
                            '${(saran!.skor * 100).round()}%)',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.photo_camera, size: 20, color: SaberColors.primaryDark),
          ],
        ),
      ),
    );
  }
}

/// Kartu titik lokasi GPS.
class _KartuLokasi extends StatelessWidget {
  const _KartuLokasi({
    required this.titik,
    required this.duplicate,
  });

  final LatLng titik;
  final bool duplicate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Row(
        children: [
          const SaberPhotoPlaceholder(
            size: 48,
            assetPath: 'assets/img/saber_svc_map.svg',
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jl. Tukad Yeh Aya No. 42',
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                Text(
                  '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
                  style: SaberTypography.bodyMd.copyWith(color: SaberColors.primaryDark),
                ),
                Text(
                  duplicate
                      ? 'Ada laporan serupa dalam radius 50m'
                      : 'Titik aman · Belum ada laporan serupa radius 50m',
                  style: SaberTypography.labelSm.copyWith(
                    color: duplicate ? SaberColors.statusTerlambat : SaberColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip pilihan jenis sampah.
class _ChipJenis extends StatelessWidget {
  const _ChipJenis({required this.label, required this.aktif, required this.onTap});

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.md),
        decoration: BoxDecoration(
          color: aktif ? SaberColors.primaryDark : SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.sm),
          border: Border.all(
            color: aktif ? SaberColors.primaryDark : SaberColors.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: aktif ? SaberColors.onPrimary : SaberColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
