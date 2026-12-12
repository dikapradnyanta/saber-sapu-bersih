import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

/// Tiga halaman onboarding Saber, mengikuti desain Stitch.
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
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: PageView(
          controller: _controller,
          onPageChanged: (_) {},
          children: [
            _HalamanSatu(
              judul: _judul[0],
              deskripsi: _deskripsi[0],
              dots: _dots(0, SaberColors.surface, SaberColors.surface),
              onLewati: _lewati,
              onLanjut: () => _ke(1),
            ),
            _HalamanDua(
              judul: _judul[1],
              deskripsi: _deskripsi[1],
              dots: _dots(1, SaberColors.secondary, SaberColors.disabled),
              onLewati: _lewati,
              onLanjut: () => _ke(2),
            ),
            _HalamanTiga(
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

/// Halaman 1: bagian atas putih berisi ilustrasi, bagian bawah hijau berisi teks.
class _HalamanSatu extends StatelessWidget {
  const _HalamanSatu({
    required this.judul,
    required this.deskripsi,
    required this.dots,
    required this.onLewati,
    required this.onLanjut,
  });

  final String judul;
  final String deskripsi;
  final Widget dots;
  final VoidCallback onLewati;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            children: [
              _HeaderLewati(onLewati: onLewati),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: const SaberIllustrationView(SaberIllustration.lapor),
                ),
              ),
            ],
          ),
        ),
        const SaberWaveDivider(
          bottomColor: SaberColors.primaryDark,
          wave: SaberWave.immutable,
        ),
        Expanded(
          flex: 4,
          child: ColoredBox(
            color: SaberColors.primaryDark,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: _TeksOnboarding(judul: judul, deskripsi: deskripsi),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      dots,
                      SaberRoundArrowButton(onPressed: onLanjut),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Halaman 2: bagian atas teal berisi teks, bagian bawah putih berisi ilustrasi.
class _HalamanDua extends StatelessWidget {
  const _HalamanDua({
    required this.judul,
    required this.deskripsi,
    required this.dots,
    required this.onLewati,
    required this.onLanjut,
  });

  final String judul;
  final String deskripsi;
  final Widget dots;
  final VoidCallback onLewati;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: ColoredBox(
            color: SaberColors.secondary,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.pageMargin),
              child: Column(
                children: [
                  _HeaderLewati(onLewati: onLewati, color: SaberColors.onPrimary),
                  const Spacer(),
                  _TeksOnboarding(
                    judul: judul,
                    deskripsi: deskripsi,
                    centered: true,
                  ),
                  const SizedBox(height: SaberSpacing.xl),
                ],
              ),
            ),
          ),
        ),
        const SaberWaveDivider(
          bottomColor: SaberColors.secondary,
          wave: SaberWave.turun,
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Center(child: SaberIllustrationView(SaberIllustration.status)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    dots,
                    SaberRoundArrowButton(
                      onPressed: onLanjut,
                      background: SaberColors.secondary,
                      foreground: SaberColors.onPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Halaman 3: seperti halaman 1, tapi bagian bawah memakai tombol "Mulai sekarang".
class _HalamanTiga extends StatelessWidget {
  const _HalamanTiga({
    required this.judul,
    required this.deskripsi,
    required this.dots,
    required this.onMulai,
  });

  final String judul;
  final String deskripsi;
  final Widget dots;
  final VoidCallback onMulai;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            children: [
              const _HeaderHitung(),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: const SaberIllustrationView(SaberIllustration.poin),
                ),
              ),
            ],
          ),
        ),
        const SaberWaveDivider(
          bottomColor: SaberColors.primaryDark,
          wave: SaberWave.turun,
        ),
        Expanded(
          flex: 4,
          child: ColoredBox(
            color: SaberColors.primaryDark,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: _TeksOnboarding(judul: judul, deskripsi: deskripsi),
                    ),
                  ),
                  Column(
                    children: [
                      dots,
                      const SizedBox(height: SaberSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: onMulai,
                          style: FilledButton.styleFrom(
                            backgroundColor: SaberColors.surface,
                            foregroundColor: SaberColors.primaryDark,
                            shape: const StadiumBorder(),
                            textStyle: SaberTypography.labelLg,
                          ),
                          child: const Text('Mulai sekarang'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Header onboarding: logo Saber di kiri, tombol Lewati di kanan.
class _HeaderLewati extends StatelessWidget {
  const _HeaderLewati({required this.onLewati, this.color = SaberColors.primaryDark});

  final VoidCallback onLewati;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SaberBrandMark(color: color),
          TextButton(
            onPressed: onLewati,
            style: TextButton.styleFrom(foregroundColor: color),
            child: Text(
              'Lewati',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header halaman terakhir: penanda "3 dari 3".
class _HeaderHitung extends StatelessWidget {
  const _HeaderHitung();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SaberBrandMark(),
          Text(
            '3 dari 3',
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: SaberColors.textVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul dan deskripsi di bagian berwarna.
class _TeksOnboarding extends StatelessWidget {
  const _TeksOnboarding({
    required this.judul,
    required this.deskripsi,
    this.centered = false,
  });

  final String judul;
  final String deskripsi;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            judul,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: SaberTypography.headlineLg.copyWith(color: SaberColors.onPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            deskripsi,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: SaberTypography.bodyMd.copyWith(
              color: SaberColors.onPrimary.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
