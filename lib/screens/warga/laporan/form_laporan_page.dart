import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/ai/deteksi_foto_ai.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/domain/ai_saran.dart';
import 'package:saber/domain/duplicate.dart';
import 'laporan_terkirim_page.dart';
import 'pilih_titik_lokasi_page.dart';
import 'widgets/chip_jenis.dart';
import 'widgets/kartu_lokasi.dart';
import 'widgets/kotak_foto.dart';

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
  String? _alamat;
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
    final TitikLokasi? hasil = await Navigator.of(context).push<TitikLokasi>(
      MaterialPageRoute<TitikLokasi>(
        builder: (_) => PilihTitikLokasiPage(awal: _titik, alamatAwal: _alamat),
      ),
    );
    if (hasil != null && mounted) {
      setState(() {
        _titik = hasil.titik;
        _alamat = hasil.alamat;
      });
    }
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
        // shortcut: alamat kosong kalau geocoding gagal, supaya laporan tetap
        // bisa terkirim. Upgrade kalau ada layanan alamat lain.
        alamat: (_alamat ?? '').isEmpty
            ? '${_titik.latitude.toStringAsFixed(4)}, ${_titik.longitude.toStringAsFixed(4)}'
            : _alamat,
        jenisSampah: _jenis,
        fotoUrl: _foto?.path,
        aiLabel: _saran == null ? null : verdictAiLabels[_saran!.verdict],
        aiSkor: _saran?.skor,
      );
      if (!mounted) return;
      try {
        context.read<SaberState>().terapkanOptimistik(laporan);
      } on ProviderNotFoundException {
        // Diabaikan saat form dibuka tanpa Provider<SaberState>.
      }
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

    return SaberScaffold(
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
                    SaberSectionTitle(
                      judul: 'Foto Tumpukan Sampah',
                      aksi: 'Wajib',
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    KotakFoto(foto: _foto, saran: _saran, onAmbil: _ambilFoto),
                    const SizedBox(height: SaberSpacing.xl),
                    SaberSectionTitle(
                      judul: 'Titik Lokasi GPS',
                      aksi: 'Pilih di peta',
                      aksiWarna: SaberColors.primaryDark,
                      onAksi: _pilihDiPeta,
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    KartuLokasi(
                      titik: _titik,
                      alamat: _alamat,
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
                            (String j) => ChipJenis(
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

