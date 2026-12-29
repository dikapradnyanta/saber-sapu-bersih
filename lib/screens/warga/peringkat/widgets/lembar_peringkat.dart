import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'baris_peringkat.dart';

/// Lembar putih di bawah panggung: peringkat sisanya dan posisi sendiri.
///
/// Kartu "Posisi Kamu" hanya di-pin di bawah saat baris peringkat pengguna
/// tidak sedang terlihat di daftar (mis. peringkat #20), sehingga tidak ada
/// duplikasi data saat baris tersebut sudah tampak di layar.
class LembarPeringkat extends StatefulWidget {
  const LembarPeringkat({
    super.key,
    required this.profil,
    required this.idSaya,
    required this.poin,
  });

  /// Semua profil, sudah terurut dari poin tertinggi.
  final List<Profile> profil;
  final String? idSaya;
  final int Function(Profile) poin;

  @override
  State<LembarPeringkat> createState() => _LembarPeringkatState();
}

class _LembarPeringkatState extends State<LembarPeringkat> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _kunciViewport = GlobalKey();
  final GlobalKey _kunciBarisSaya = GlobalKey();
  final ValueNotifier<bool> _barisSayaTerlihat = ValueNotifier<bool>(false);

  bool _jadwalCekAktif = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_jadwalkanCekVisibilitas);
    _jadwalkanCekVisibilitas();
  }

  @override
  void didUpdateWidget(covariant LembarPeringkat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profil != widget.profil || oldWidget.idSaya != widget.idSaya) {
      _jadwalkanCekVisibilitas();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_jadwalkanCekVisibilitas);
    _scrollController.dispose();
    _barisSayaTerlihat.dispose();
    super.dispose();
  }

  void _jadwalkanCekVisibilitas() {
    if (_jadwalCekAktif) return;
    _jadwalCekAktif = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _jadwalCekAktif = false;
      if (!mounted) return;
      _periksaVisibilitas();
    });
  }

  void _periksaVisibilitas() {
    final RenderObject? viewportObj =
        _kunciViewport.currentContext?.findRenderObject();
    final RenderObject? itemObj =
        _kunciBarisSaya.currentContext?.findRenderObject();

    bool terlihat = false;
    if (viewportObj is RenderBox &&
        viewportObj.attached &&
        itemObj is RenderBox &&
        itemObj.attached) {
      final double top = itemObj
          .localToGlobal(Offset.zero, ancestor: viewportObj)
          .dy;
      final double bottom = top + itemObj.size.height;
      final double tinggi = viewportObj.size.height;

      // Hysteresis agar pin tidak berkedip saat baris pas di batas viewport.
      if (_barisSayaTerlihat.value) {
        terlihat = bottom > 4 && top < tinggi - 4;
      } else {
        terlihat = bottom > 20 && top < tinggi - 20;
      }
    }

    if (terlihat != _barisSayaTerlihat.value) {
      _barisSayaTerlihat.value = terlihat;
    }
  }

  void _gulirKeBarisSaya(int indexDiSisanya, int totalSisanya) {
    if (!_scrollController.hasClients || totalSisanya <= 0) return;
    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double target =
        (maxScroll * (indexDiSisanya / totalSisanya)).clamp(0.0, maxScroll);
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Profile> sisanya = widget.profil.skip(3).toList();

    final int indexSaya = widget.idSaya == null
        ? -1
        : widget.profil.indexWhere((Profile p) => p.id == widget.idSaya);
    final Profile? saya = indexSaya < 0 ? null : widget.profil[indexSaya];
    final int poinSaya = saya == null ? 0 : widget.poin(saya);
    final int poinTigaBesar =
        widget.profil.length >= 3 ? widget.poin(widget.profil[2]) : 0;
    final int kurang = poinTigaBesar - poinSaya;

    return Container(
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.xl,
        SaberSpacing.pageMargin,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peringkat Lainnya',
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SaberColors.textPrimary,
                ),
              ),
              Text(
                '+10 poin / tuntas',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.sm),
          Expanded(
            child: Stack(
              children: [
                KeyedSubtree(
                  key: _kunciViewport,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _barisSayaTerlihat,
                    builder: (BuildContext context, bool terlihat, _) {
                      final bool adaPin =
                          saya != null && indexSaya >= 3 && !terlihat;
                      return ListView.separated(
                        controller: _scrollController,
                        padding: EdgeInsets.only(
                          bottom: adaPin ? 84 : SaberSpacing.md,
                        ),
                        itemCount: sisanya.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, color: SaberColors.border),
                        itemBuilder: (BuildContext context, int i) {
                          final Profile p = sisanya[i];
                          final bool adalahSaya = p.id == widget.idSaya;
                          return BarisPeringkat(
                            key: adalahSaya ? _kunciBarisSaya : null,
                            peringkat: 4 + i,
                            profil: p,
                            poin: widget.poin(p),
                            saya: adalahSaya,
                          );
                        },
                      );
                    },
                  ),
                ),
                if (saya != null && indexSaya >= 3)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: SaberSpacing.md,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _barisSayaTerlihat,
                      builder: (BuildContext context, bool terlihat, Widget? child) {
                        return IgnorePointer(
                          ignoring: terlihat,
                          child: AnimatedSlide(
                            offset: terlihat
                                ? const Offset(0, 0.35)
                                : Offset.zero,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutCubic,
                            child: AnimatedOpacity(
                              opacity: terlihat ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeOutCubic,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: InkWell(
                        borderRadius: BorderRadius.circular(SaberRadius.md),
                        onTap: () =>
                            _gulirKeBarisSaya(indexSaya - 3, sisanya.length),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SaberSpacing.md,
                            vertical: SaberSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: SaberColors.primaryTint,
                            borderRadius:
                                BorderRadius.circular(SaberRadius.md),
                            border: Border.all(
                              color:
                                  SaberColors.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '#${indexSaya + 1}',
                                style: SaberTypography.labelLg.copyWith(
                                  color: SaberColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: SaberSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Posisi Kamu',
                                      style: SaberTypography.bodyMd.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: SaberColors.primaryDark,
                                      ),
                                    ),
                                    Text(
                                      '$kurang poin lagi ke 3 besar',
                                      style: SaberTypography.labelSm.copyWith(
                                        color: SaberColors.textVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$poinSaya poin',
                                style: SaberTypography.titleMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: SaberColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
