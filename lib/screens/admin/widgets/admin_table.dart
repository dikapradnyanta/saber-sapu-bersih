import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris tabel: judul, isi, dan lebar kolom.
class AdminTableRow extends StatelessWidget {
  const AdminTableRow({
    super.key,
    required this.sel,
    required this.judul,
    this.kolom = const <Widget>[],
    this.flexKolom = const <int>[],
    this.onTap,
  });

  final bool sel;
  final Widget judul;
  final List<Widget> kolom;

  /// Lebar tiap kolom (flex). Kosong = semua kolom sama lebar.
  final List<int> flexKolom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: sel ? SaberColors.primaryTint.withValues(alpha: 0.55) : null,
          border: const Border(
            bottom: BorderSide(color: SaberColors.border),
          ),
        ),
        child: Row(
          children: [
            Expanded(flex: 5, child: judul),
            for (int i = 0; i < kolom.length; i++) ...[
              const SizedBox(width: SaberSpacing.md),
              Expanded(flex: i < flexKolom.length ? flexKolom[i] : 3, child: kolom[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kepala kolom tabel.
class AdminTableHead extends StatelessWidget {
  const AdminTableHead({super.key, required this.judul, this.flexKolom = const <int>[]});

  final List<String> judul;

  /// Lebar tiap kolom (flex), harus sama dengan barisnya.
  final List<int> flexKolom;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SaberColors.border)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < judul.length; i++)
            Expanded(
              flex: i == 0 ? 5 : (i - 1 < flexKolom.length ? flexKolom[i - 1] : 3),
              child: Text(
                judul[i],
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
