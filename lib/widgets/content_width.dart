import 'package:flutter/material.dart';

/// Scaffold SaBer yang membatasi lebar isinya.
///
/// Latar Scaffold tetap memenuhi layar, tapi isinya dipusatkan dengan lebar
/// tetap supaya tidak melebar di tablet, desktop, dan web. Di HP lebarnya
/// tidak berubah sama sekali.
class SaberScaffold extends StatelessWidget {
  const SaberScaffold({
    super.key,
    this.backgroundColor,
    this.body,
    this.bottomNavigationBar,
    this.appBar,
    this.lebarMaks = 640,
  });

  final Color? backgroundColor;
  final Widget? body;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget? appBar;

  /// Lebar maksimum isi, dalam piksel logis.
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: body == null
          ? null
          : SaberContent(lebarMaks: lebarMaks, child: body!),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

/// Pembatas lebar isi layar.
///
/// Di HP lebarnya tidak berubah sama sekali, karena [lebarMaks] lebih besar
/// dari lebar HP. Di tablet, desktop, dan web, isi dipusatkan dengan lebar
/// yang tetap enak dibaca, bukan melebar mengikuti jendela.
class SaberContent extends StatelessWidget {
  const SaberContent({
    super.key,
    required this.child,
    this.lebarMaks = 640,
  });

  /// Isi layar yang dibatasi lebarnya.
  final Widget child;

  /// Lebar maksimum isi, dalam piksel logis.
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebarMaks),
        child: child,
      ),
    );
  }
}
