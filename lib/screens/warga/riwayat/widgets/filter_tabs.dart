import 'package:flutter/material.dart';

import 'package:saber/screens/warga/riwayat/filter_status.dart';
import 'package:saber/widgets.dart';

/// Tab filter status.
class FilterTabs extends StatelessWidget {
  const FilterTabs({super.key, required this.filter, required this.onUbah});

  final FilterStatus filter;
  final ValueChanged<FilterStatus> onUbah;

  @override
  Widget build(BuildContext context) {
    const List<(FilterStatus, String)> tab = [
      (FilterStatus.semua, 'Semua'),
      (FilterStatus.proses, 'Proses'),
      (FilterStatus.selesai, 'Selesai'),
      (FilterStatus.ditolak, 'Ditolak'),
    ];

    return SaberPillTabs(
      children: [
        for (final (FilterStatus status, String label) in tab)
          SaberPillTab(
            label: label,
            aktif: status == filter,
            onTap: () => onUbah(status),
          ),
      ],
    );
  }
}
