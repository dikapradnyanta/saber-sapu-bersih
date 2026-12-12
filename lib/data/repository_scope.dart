import 'package:flutter/widgets.dart';

import 'repositories.dart';

/// Menyediakan [SaberRepository] ke seluruh pohon widget.
///
/// Dipakai supaya layar tidak pernah membuat repository sendiri, sehingga
/// sumber data cukup diganti di satu tempat.
class SaberScope extends InheritedWidget {
  const SaberScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final SaberRepository repository;

  static SaberRepository of(BuildContext context) {
    final SaberScope? scope =
        context.dependOnInheritedWidgetOfExactType<SaberScope>();
    assert(scope != null, 'SaberScope tidak ditemukan di atas widget ini');
    return scope!.repository;
  }

  @override
  bool updateShouldNotify(SaberScope oldWidget) =>
      oldWidget.repository != repository;
}
