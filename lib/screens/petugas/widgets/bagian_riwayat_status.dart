import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'info_kartu.dart';

/// Tahap pada timeline riwayat perubahan status laporan.
enum _TahapState { selesai, aktif, ditolak, menunggu }

class _ItemTimeline {
  const _ItemTimeline({
    required this.status,
    required this.state,
    required this.deskripsi,
    this.waktu,
  });

  final ReportStatus status;
  final _TahapState state;
  final String deskripsi;
  final DateTime? waktu;
}

/// Riwayat perubahan status laporan dalam bentuk vertical timeline stepper.
class BagianRiwayatStatus extends StatelessWidget {
  const BagianRiwayatStatus({
    super.key,
    required this.statusSaatIni,
    required this.dibuatPada,
    required this.sedangMemuat,
    required this.errorInfo,
    required this.riwayat,
    required this.onCobaLagi,
    this.selesaiPada,
  });

  final ReportStatus statusSaatIni;
  final DateTime dibuatPada;
  final DateTime? selesaiPada;
  final bool sedangMemuat;
  final String? errorInfo;
  final List<ReportStatusLog> riwayat;
  final VoidCallback onCobaLagi;

  static const List<ReportStatus> _alurNormal = <ReportStatus>[
    ReportStatus.dilaporkan,
    ReportStatus.diverifikasi,
    ReportStatus.diangkut,
    ReportStatus.selesai,
  ];

  @override
  Widget build(BuildContext context) {
    final List<_ItemTimeline> items = _bangunTimeline();

    return InfoKartu(
      children: [
        Text(
          'Riwayat Perubahan Status',
          style: SaberTypography.titleMd.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textPrimary,
          ),
        ),
        const SizedBox(height: SaberSpacing.md),
        if (sedangMemuat)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: SaberSpacing.sm),
            child: LinearProgressIndicator(color: SaberColors.primary),
          )
        else if (errorInfo != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  errorInfo!,
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: onCobaLagi,
                child: const Text('Coba Lagi'),
              ),
            ],
          )
        else
          Column(
            children: [
              for (int i = 0; i < items.length; i++)
                _BarisTimeline(
                  item: items[i],
                  adalahTerakhir: i == items.length - 1,
                  garisAktif: _garisAktifSetelah(items, i),
                ),
            ],
          ),
      ],
    );
  }

  List<_ItemTimeline> _bangunTimeline() {
    final Map<ReportStatus, DateTime> waktuLog = <ReportStatus, DateTime>{};
    for (final ReportStatusLog log in riwayat) {
      waktuLog[log.keStatus] = log.waktu;
    }

    if (statusSaatIni == ReportStatus.ditolak) {
      final List<_ItemTimeline> hasil = <_ItemTimeline>[
        _ItemTimeline(
          status: ReportStatus.dilaporkan,
          state: _TahapState.selesai,
          deskripsi: _deskripsiStatus(ReportStatus.dilaporkan),
          waktu: waktuLog[ReportStatus.dilaporkan] ?? dibuatPada,
        ),
      ];
      for (final ReportStatus s in _alurNormal.skip(1)) {
        final DateTime? waktu = waktuLog[s];
        if (waktu != null) {
          hasil.add(
            _ItemTimeline(
              status: s,
              state: _TahapState.selesai,
              deskripsi: _deskripsiStatus(s),
              waktu: waktu,
            ),
          );
        }
      }
      hasil.add(
        _ItemTimeline(
          status: ReportStatus.ditolak,
          state: _TahapState.ditolak,
          deskripsi: _deskripsiStatus(ReportStatus.ditolak),
          waktu: waktuLog[ReportStatus.ditolak],
        ),
      );
      return hasil;
    }

    final int indeksAktif = _alurNormal.indexOf(statusSaatIni);
    return <_ItemTimeline>[
      for (int i = 0; i < _alurNormal.length; i++)
        _buatItemNormal(
          status: _alurNormal[i],
          indeks: i,
          indeksAktif: indeksAktif,
          waktuLog: waktuLog,
        ),
    ];
  }

  _ItemTimeline _buatItemNormal({
    required ReportStatus status,
    required int indeks,
    required int indeksAktif,
    required Map<ReportStatus, DateTime> waktuLog,
  }) {
    final _TahapState state;
    if (statusSaatIni == ReportStatus.selesai || indeks <= indeksAktif) {
      state = _TahapState.selesai;
    } else if (indeks == indeksAktif + 1) {
      state = _TahapState.aktif;
    } else {
      state = _TahapState.menunggu;
    }

    DateTime? waktu = waktuLog[status];
    if (waktu == null && status == ReportStatus.dilaporkan) {
      waktu = dibuatPada;
    } else if (waktu == null &&
        status == ReportStatus.selesai &&
        statusSaatIni == ReportStatus.selesai) {
      waktu = selesaiPada;
    }

    return _ItemTimeline(
      status: status,
      state: state,
      deskripsi: _deskripsiStatus(status),
      waktu: state == _TahapState.selesai ? waktu : null,
    );
  }

  bool _garisAktifSetelah(List<_ItemTimeline> items, int indeks) {
    if (indeks >= items.length - 1) return false;
    final _TahapState saat = items[indeks].state;
    final _TahapState berikut = items[indeks + 1].state;
    return saat == _TahapState.selesai &&
        (berikut == _TahapState.selesai ||
            berikut == _TahapState.aktif ||
            berikut == _TahapState.ditolak);
  }

  static String _deskripsiStatus(ReportStatus status) => switch (status) {
    ReportStatus.dilaporkan => 'Laporan masuk dan menunggu verifikasi petugas',
    ReportStatus.diverifikasi => 'Titik valid dan siap dijadwalkan angkut',
    ReportStatus.diangkut => 'Armada sedang menuju atau mengangkut sampah',
    ReportStatus.selesai => 'Lokasi telah dibersihkan (+10 poin warga)',
    ReportStatus.ditolak => 'Laporan ditolak (tidak valid atau duplikat)',
  };
}

class _BarisTimeline extends StatelessWidget {
  const _BarisTimeline({
    required this.item,
    required this.adalahTerakhir,
    required this.garisAktif,
  });

  final _ItemTimeline item;
  final bool adalahTerakhir;
  final bool garisAktif;

  @override
  Widget build(BuildContext context) {
    final bool menunggu = item.state == _TahapState.menunggu;
    final Color warnaGaris = item.state == _TahapState.ditolak
        ? SaberColors.statusTerlambat
        : (garisAktif ? SaberColors.primary : SaberColors.border);

    final String teksWaktu = item.waktu != null
        ? formatTanggalJam(item.waktu!)
        : (item.state == _TahapState.aktif ? 'Tahap saat ini' : 'Menunggu');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                _IkonTahap(state: item.state),
                if (!adalahTerakhir) ...[
                  const SizedBox(height: 4),
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: warnaGaris,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: adalahTerakhir ? 0 : SaberSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teksWaktu,
                    style: SaberTypography.labelSm.copyWith(
                      color: item.state == _TahapState.aktif
                          ? SaberColors.primary
                          : SaberColors.textSecondary,
                      fontWeight: item.state == _TahapState.aktif
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusLabel(item.status),
                    style: SaberTypography.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: menunggu
                          ? SaberColors.textSecondary
                          : SaberColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.deskripsi,
                    style: SaberTypography.labelSm.copyWith(
                      color: menunggu
                          ? SaberColors.disabled
                          : SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IkonTahap extends StatelessWidget {
  const _IkonTahap({required this.state});

  final _TahapState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      _TahapState.selesai => Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: SaberColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          size: 15,
          color: SaberColors.onPrimary,
        ),
      ),
      _TahapState.aktif => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: SaberColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: SaberColors.primary, width: 1.5),
        ),
        child: const Icon(
          Icons.schedule,
          size: 15,
          color: SaberColors.primary,
        ),
      ),
      _TahapState.ditolak => Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: SaberColors.statusTerlambat,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.close,
          size: 15,
          color: SaberColors.onPrimary,
        ),
      ),
      _TahapState.menunggu => Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: SaberColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: SaberColors.border, width: 1.5),
        ),
        child: const Icon(
          Icons.schedule,
          size: 15,
          color: SaberColors.textSecondary,
        ),
      ),
    };
  }
}
