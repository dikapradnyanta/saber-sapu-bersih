import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';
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
  LatLng _titik = _titikAwal;
  String _jenis = 'Rumah Tangga';
  bool _mengambilLokasi = false;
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
    if (foto != null && mounted) setState(() => _foto = foto);
  }

  Future<void> _ambilLokasi() async {
    setState(() => _mengambilLokasi = true);
    try {
      LocationPermission izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        _pesan('Izin lokasi ditolak. Pilih titik lokasi secara manual di peta.');
        return;
      }

      final Position posisi = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() => _titik = LatLng(posisi.latitude, posisi.longitude));
    } catch (_) {
      if (mounted) _pesan('Gagal mengambil lokasi. Pilih titik lokasi secara manual di peta.');
    } finally {
      if (mounted) setState(() => _mengambilLokasi = false);
    }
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
      await repo.kirimLaporan(
        pelaporId: 'warga-1',
        lat: _titik.latitude,
        lon: _titik.longitude,
        keterangan: _keterangan.text.trim().isEmpty
            ? '$_jenis di ${_titik.latitude.toStringAsFixed(4)}, ${_titik.longitude.toStringAsFixed(4)}'
            : _keterangan.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LaporanTerkirimPage()),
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
                      aksiWarna: SaberColors.secondary,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    _KotakFoto(foto: _foto, onAmbil: _ambilFoto),
                    const SizedBox(height: SaberSpacing.xl),
                    _JudulBagian(
                      judul: 'Titik Lokasi GPS',
                      aksi: 'Pilih di peta',
                      onAksi: _pilihDiPeta,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    _KartuLokasi(
                      titik: _titik,
                      duplicate: dekat,
                      onAmbil: _mengambilLokasi ? null : _ambilLokasi,
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    Text(
                      'Jenis Sampah',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: SaberSpacing.md,
                      crossAxisSpacing: SaberSpacing.md,
                      childAspectRatio: 2.2,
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
                    const SizedBox(height: SaberSpacing.md),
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
                    const SizedBox(height: SaberSpacing.xl),
                    SaberPrimaryButton(
                      label: 'Kirim Laporan',
                      onPressed: _mengirim ? null : _kirim,
                    ),
                  ],
                );
              },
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
    this.aksiWarna = SaberColors.primaryDark,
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

/// Kotak ambil foto.
class _KotakFoto extends StatelessWidget {
  const _KotakFoto({required this.foto, required this.onAmbil});

  final XFile? foto;
  final VoidCallback onAmbil;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAmbil,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xl),
        decoration: BoxDecoration(
          color: SaberColors.surfaceContainer,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          border: Border.all(color: SaberColors.primaryTint),
        ),
        child: Column(
          children: [
            if (foto != null && foto!.path.startsWith('http'))
              ClipRRect(
                borderRadius: BorderRadius.circular(SaberRadius.sm),
                child: Image.network(
                  foto!.path,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.photo_camera,
                    size: 22,
                    color: SaberColors.primaryDark,
                  ),
                ),
              )
            else
              // shortcut: foto di perangkat belum diunggah ke server, jadi belum ada pratinjau.
              const Icon(Icons.photo_camera, size: 22, color: SaberColors.primaryDark),
            const SizedBox(height: SaberSpacing.sm),
            Text(
              foto == null ? 'Ambil atau pilih foto' : 'Ganti foto',
              style: SaberTypography.titleMd.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.primaryDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Pastikan tumpukan terlihat jelas',
              style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
            ),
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
    required this.onAmbil,
  });

  final LatLng titik;
  final bool duplicate;
  final VoidCallback? onAmbil;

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
                const SizedBox(height: 2),
                Text(
                  '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
                  style: SaberTypography.bodyMd.copyWith(color: SaberColors.primaryDark),
                ),
                const SizedBox(height: 2),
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
          if (onAmbil != null)
            IconButton(
              onPressed: onAmbil,
              icon: const Icon(Icons.my_location, color: SaberColors.primaryDark),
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
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? SaberColors.primaryTint : SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          border: Border.all(
            color: aktif ? SaberColors.primary : SaberColors.border,
            width: aktif ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: SaberTypography.labelLg.copyWith(
            color: aktif ? SaberColors.primaryDark : SaberColors.textVariant,
          ),
        ),
      ),
    );
  }
}
