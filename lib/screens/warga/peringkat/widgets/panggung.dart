import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'filter_periode.dart';
import 'kolom_podium.dart';
import 'package:saber/screens/warga/peringkat/periode.dart';

/// Panggung hijau: filter periode dan tiga teratas.
class Panggung extends StatelessWidget {
  const Panggung({
    super.key,
    required this.profil,
    required this.periode,
    required this.poin,
    required this.onUbahPeriode,
  });

  final List<Profile> profil;
  final Periode periode;
  final int Function(Profile) poin;
  final ValueChanged<Periode> onUbahPeriode;

  @override
  Widget build(BuildContext context) {
    // Susunan panggung: runner kedua, kampiun pertama, ketiga.
    final Profile? runner = profil.length > 1 ? profil[1] : null;
    final Profile? kampiun = profil.isNotEmpty ? profil[0] : null;
    final Profile? ketiga = profil.length > 2 ? profil[2] : null;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF027A0C), SaberColors.primary, Color(0xFF3FCB2B)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        SaberSpacing.xxl,
      ),
      child: Column(
        children: [
          FilterPeriode(periode: periode, onUbah: onUbahPeriode),
          const SizedBox(height: SaberSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: KolomPodium(
                  profil: runner,
                  poin: runner == null ? 0 : poin(runner),
                  peringkat: 2,
                ),
              ),
              const SizedBox(width: SaberSpacing.sm),
              Expanded(
                child: KolomPodium(
                  profil: kampiun,
                  poin: kampiun == null ? 0 : poin(kampiun),
                  peringkat: 1,
                ),
              ),
              const SizedBox(width: SaberSpacing.sm),
              Expanded(
                child: KolomPodium(
                  profil: ketiga,
                  poin: ketiga == null ? 0 : poin(ketiga),
                  peringkat: 3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
