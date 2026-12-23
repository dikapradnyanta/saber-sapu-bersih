import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'widgets/halaman_dua.dart';
import 'widgets/halaman_satu.dart';
import 'widgets/halaman_tiga.dart';

/// Tiga halaman onboarding SaBer, mengikuti desain Stitch.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();

  static const List<String> _judul = [
    'Laporkan sampah liar dalam hitungan detik',
    'Pantau status hingga tuntas diangkut',
    'Kumpulkan +10 poin tiap laporan selesai',
  ];

  static const List<String> _deskripsi = [
    'Ambil foto tumpukan sampah, tandai titik GPS otomatis, dan kirim laporan langsung ke petugas.',
    'Ikuti perkembangan laporanmu dari Dilaporkan, Diverifikasi, Diangkut, hingga Selesai secara transparan.',
    'Jadilah kontributor aktif di lingkunganmu dan naiki papan peringkat warga peduli kebersihan.',
  ];

  void _ke(int index) {
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: PageView(
          controller: _controller,
          onPageChanged: (_) {},
          children: [
            HalamanSatu(
              judul: _judul[0],
              deskripsi: _deskripsi[0],
              dots: _dots(0, SaberColors.surface, SaberColors.surface),
              onLewati: _lewati,
              onLanjut: () => _ke(1),
            ),
            HalamanDua(
              judul: _judul[1],
              deskripsi: _deskripsi[1],
              dots: _dots(1, SaberColors.secondary, SaberColors.disabled),
              onLewati: _lewati,
              onLanjut: () => _ke(2),
            ),
            HalamanTiga(
              judul: _judul[2],
              deskripsi: _deskripsi[2],
              dots: _dots(2, SaberColors.surface, SaberColors.surface),
              onMulai: _lewati,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dots(int active, Color aktif, Color nonAktif) => SaberPageDots(
    count: 3,
    activeIndex: active,
    activeColor: aktif,
    inactiveColor: nonAktif.withValues(alpha: 0.4),
  );

  void _lewati() {
    Navigator.of(context).pushReplacementNamed('/pilih-peran');
  }
}

