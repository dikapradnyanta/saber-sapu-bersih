import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';

/// Kepala beranda: lokasi aktif dan tombol notifikasi.
class HeaderLokasi extends StatefulWidget {
  const HeaderLokasi({super.key, required this.onNotifikasi});

  final VoidCallback onNotifikasi;

  @override
  State<HeaderLokasi> createState() => _HeaderLokasiState();
}

class _HeaderLokasiState extends State<HeaderLokasi> {
  static const LokasiService _lokasi = LokasiService();

  String _kecamatan = 'Lokasi belum terdeteksi';
  String _alamat = 'Izinkan akses lokasi untuk melihat alamat';

  @override
  void initState() {
    super.initState();
    _muatAlamat();
  }

  /// Isi header dengan lokasi sekarang.
  ///
  /// Urutannya: alamat tersimpan dipakai duluan supaya header tidak kosong,
  /// lalu lokasi GPS dicoba. Kalau GPS atau geocoding gagal, alamat tersimpan
  /// tetap dipakai.
  Future<void> _muatAlamat() async {
    final AlamatRingkas? tersimpan = await CacheAlamat.baca();
    if (tersimpan != null && mounted) {
      setState(() {
        _kecamatan = tersimpan.kecamatan;
        _alamat = tersimpan.jalan;
      });
    }

    final ({LatLng? titik, GagalLokasi? gagal}) posisi = await _lokasi.posisiSaya();
    final LatLng? titik = posisi.titik;
    if (titik == null) return;

    final AlamatRingkas? ringkas =
        await _lokasi.alamatRingkasDariKoordinat(titik);
    if (ringkas == null) return;

    await CacheAlamat.simpan(ringkas);
    if (!mounted) return;
    setState(() {
      _kecamatan = ringkas.kecamatan;
      _alamat = ringkas.jalan;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground()),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 20, color: SaberColors.onPrimary),
                const SizedBox(width: SaberSpacing.sm),
                Expanded(
                  child: GestureDetector(
                    onTap: _muatAlamat,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _kecamatan,
                                overflow: TextOverflow.ellipsis,
                                style: SaberTypography.titleMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: SaberColors.onPrimary,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: SaberColors.onPrimary,
                            ),
                          ],
                        ),
                        Text(
                          _alamat,
                          overflow: TextOverflow.ellipsis,
                          style: SaberTypography.labelSm.copyWith(
                            color: SaberColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SaberHeaderIconButton(
                  ikon: Icons.notifications_none,
                  onPressed: widget.onNotifikasi,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
