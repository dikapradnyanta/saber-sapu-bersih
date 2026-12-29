import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/duplicate.dart';
import 'widgets/baris_cari.dart';
import 'widgets/daftar_hasil.dart';
import 'widgets/kotak_cari.dart';
import 'widgets/lembar_alamat.dart';
import 'widgets/tombol_gps.dart';

/// Layar pilihan titik lokasi di peta.
///
/// Isinya: pencarian alamat sungguhan (Nominatim), tombol "Lokasi Saya" yang
/// memakai GPS device, dan alamat yang diambil dari koordinat yang dipilih.
///
/// Titik yang dipilih selalu sama dengan tengah peta, jadi menggeser peta
/// langsung memindahkan titik dan memperbarui koordinat di lembar bawah.
class PilihTitikLokasiPage extends StatefulWidget {
  const PilihTitikLokasiPage({super.key, required this.awal, this.alamatAwal});

  /// Titik yang dipilih sebelumnya.
  final LatLng awal;

  /// Alamat titik sebelumnya, supaya tidak perlu geocoding ulang.
  final String? alamatAwal;

  @override
  State<PilihTitikLokasiPage> createState() => _PilihTitikLokasiPageState();
}

class _PilihTitikLokasiPageState extends State<PilihTitikLokasiPage> {
  static const LokasiService _lokasi = LokasiService();

  final MapController _kontrol = MapController();
  final TextEditingController _pencarian = TextEditingController();

  /// Titik terpilih. Nilainya selalu sama dengan tengah peta.
  late final ValueNotifier<LatLng> _titik;

  String? _alamat;
  bool _memuatAlamat = false;
  List<Report> _laporan = const <Report>[];
  List<HasilAlamat> _hasilCari = const <HasilAlamat>[];
  bool _mencari = false;
  bool _mengambilGps = false;
  Timer? _jedaCari;
  Timer? _jedaAlamat;

  @override
  void initState() {
    super.initState();
    _titik = ValueNotifier<LatLng>(widget.awal);
    _alamat = widget.alamatAwal;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _muatLaporan();
  }

  @override
  void dispose() {
    _jedaCari?.cancel();
    _jedaAlamat?.cancel();
    _pencarian.dispose();
    _titik.dispose();
    super.dispose();
  }

  /// Memuat daftar laporan supaya status duplikat dihitung dari data nyata.
  Future<void> _muatLaporan() async {
    final SaberRepository repo = SaberScope.of(context);
    final List<Report> laporan = await repo.daftarLaporan();
    if (!mounted) return;
    setState(() => _laporan = laporan);
  }

  /// Menunda pencarian supaya tidak memanggil Nominatim tiap ketikan.
  void _ubahCari(String teks) {
    _jedaCari?.cancel();
    if (teks.trim().length < 3) {
      setState(() {
        _hasilCari = const <HasilAlamat>[];
        _mencari = false;
      });
      return;
    }
    _jedaCari = Timer(
      const Duration(milliseconds: 700),
      () => _cariAlamat(teks),
    );
  }

  Future<void> _cariAlamat(String teks) async {
    setState(() => _mencari = true);
    final List<HasilAlamat> hasil = await _lokasi.cariAlamat(teks);
    if (!mounted) return;
    setState(() {
      _hasilCari = hasil;
      _mencari = false;
    });
  }

  Future<void> _pilihHasil(HasilAlamat hasil) async {
    setState(() {
      _hasilCari = const <HasilAlamat>[];
      _alamat = hasil.label;
      _memuatAlamat = false;
    });
    _pencarian.clear();
    _kontrol.move(hasil.titik, _kontrol.camera.zoom);
  }

  /// Memindahkan titik ke tengah peta setiap peta digeser.
  void _petaGeser(MapCamera kamera, bool _) {
    _titik.value = kamera.center;
    _memuatAlamat = true;
    _jedaAlamat?.cancel();
    _jedaAlamat = Timer(
      const Duration(milliseconds: 800),
      () => _muatAlamat(_titik.value),
    );
  }

  /// Menempatkan titik di lokasi yang diklik pengguna.
  void _tapPeta(LatLng titik) {
    _kontrol.move(titik, _kontrol.camera.zoom);
  }

  /// Mengambil alamat dari koordinat titik terpilih.
  Future<void> _muatAlamat(LatLng titik) async {
    final String? alamat = await _lokasi.alamatDariKoordinat(titik);
    if (!mounted) return;
    setState(() {
      _alamat = alamat;
      _memuatAlamat = false;
    });
  }

  Future<void> _gpsSaya() async {
    if (_mengambilGps) return;
    setState(() => _mengambilGps = true);

    final ({LatLng? titik, GagalLokasi? gagal}) hasil = await _lokasi.posisiSaya();
    if (!mounted) return;
    setState(() => _mengambilGps = false);

    final LatLng? titik = hasil.titik;
    if (titik == null) {
      _pesan(switch (hasil.gagal) {
        GagalLokasi.izin => 'Izin lokasi ditolak. Pilih titik manual di peta.',
        GagalLokasi.layananMati => 'Lokasi HP dimatikan. Pilih titik manual di peta.',
        _ => 'Gagal membaca GPS. Pilih titik manual di peta.',
      });
      return;
    }

    _kontrol.move(titik, 17);
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  /// Menghitung apakah titik saat ini berduplikat dengan laporan lain.
  bool _duplikat(LatLng titik) {
    return findDuplicate(
      calon: LokasiLaporan(
        lat: titik.latitude,
        lon: titik.longitude,
        dibuatPada: DateTime.now(),
      ),
      existing: _laporan.map(
        (Report r) => LokasiLaporan(
          lat: r.lat,
          lon: r.lon,
          dibuatPada: r.dibuatPada,
        ),
      ),
      now: DateTime.now(),
    ) != null;
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Pilih Titik Lokasi',
            subjudul: 'Cari alamat, geser peta, atau pakai GPS',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _kontrol,
                  options: MapOptions(
                    initialCenter: widget.awal,
                    initialZoom: 16,
                    maxZoom: saberMapMaxZoom,
                    cameraConstraint: saberMapBoundsConstraint,
                    onTap: (TapPosition _, LatLng point) => _tapPeta(point),
                    onPositionChanged: _petaGeser,
                  ),
                  children: [
                    saberOsmTileLayer(),
                    // Lingkaran radius 50 meter nyata, ikut skala zoom peta.
                    ValueListenableBuilder<LatLng>(
                      valueListenable: _titik,
                      builder: (BuildContext _, LatLng titik, _) =>
                          CircleLayer(
                            circles: [
                              CircleMarker(
                                point: titik,
                                radius: radiusDuplikatMeter,
                                useRadiusInMeter: true,
                                color: SaberColors.primary.withValues(
                                  alpha: 0.15,
                                ),
                                borderStrokeWidth: 2,
                                borderColor: SaberColors.primary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ],
                          ),
                    ),
                    ValueListenableBuilder<LatLng>(
                      valueListenable: _titik,
                      builder: (BuildContext _, LatLng titik, _) => MarkerLayer(
                        markers: [
                          Marker(
                            point: titik,
                            width: 44,
                            height: 44,
                            child: const Icon(
                              Icons.location_on,
                              size: 44,
                              color: SaberColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution(
                          'OpenStreetMap contributors',
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: SaberSpacing.lg,
                  left: SaberSpacing.pageMargin,
                  right: SaberSpacing.pageMargin,
                  child: BarisCari(
                    controller: _pencarian,
                    onChanged: _ubahCari,
                    onClear: () {
                      _pencarian.clear();
                      _ubahCari('');
                    },
                  ),
                ),
                if (_mencari || _hasilCari.isNotEmpty)
                  Positioned(
                    top: 78,
                    left: SaberSpacing.pageMargin,
                    right: SaberSpacing.pageMargin,
                    child: _mencari
                        ? const KotakCari()
                        : DaftarHasil(
                            hasil: _hasilCari,
                            onPilih: _pilihHasil,
                          ),
                  ),
                Positioned(
                  right: SaberSpacing.pageMargin,
                  bottom: SaberSpacing.lg,
                  child: TombolGps(
                    memuat: _mengambilGps,
                    onTap: _gpsSaya,
                  ),
                ),
              ],
            ),
          ),
          // Lembar alamat ikut rebuild saat titik berubah, peta tidak.
          ValueListenableBuilder<LatLng>(
            valueListenable: _titik,
            builder: (BuildContext context, LatLng titik, _) => LembarAlamat(
              titik: titik,
              alamat: _memuatAlamat
                  ? null
                  : (_alamat ?? 'Alamat tidak ditemukan'),
              memuat: _memuatAlamat,
              duplikat: _duplikat(titik),
              onSimpan: () async {
                if (_memuatAlamat) await _muatAlamat(titik);
                if (!context.mounted) return;
                Navigator.of(context).pop(
                  TitikLokasi(titik: titik, alamat: _alamat ?? ''),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
