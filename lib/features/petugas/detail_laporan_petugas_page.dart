import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/status_style.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';
import '../../domain/report_status.dart';
import 'widgets/ai_saran_card.dart';

/// Halaman detail laporan untuk panel petugas (T20).
///
/// Menampilkan foto, keterangan, tanggal dibuat, pelapor, koordinat lokasi,
/// badge status, slot saran AI (T39), serta aksi Verifikasi / Tolak khusus
/// untuk peran [UserRole.petugas] sesuai aturan [canTransition].
class DetailLaporanPetugasPage extends StatefulWidget {
  const DetailLaporanPetugasPage({
    super.key,
    required this.laporan,
    this.peranPengguna = UserRole.petugas,
    this.onStatusBerubah,
  });

  final Report laporan;
  final UserRole peranPengguna;

  /// Dipanggil setelah status berhasil diperbarui agar daftar (T19) ikut refresh.
  final ValueChanged<Report>? onStatusBerubah;

  @override
  State<DetailLaporanPetugasPage> createState() =>
      _DetailLaporanPetugasPageState();
}

class _DetailLaporanPetugasPageState extends State<DetailLaporanPetugasPage> {
  SaberRepository? _repo;
  late Report _laporan;

  bool _sedangMemuatInfo = true;
  bool _sedangMemprosesAksi = false;
  String? _errorInfo;
  String? _namaPelapor;
  List<ReportStatusLog> _riwayatStatus = const <ReportStatusLog>[];

  @override
  void initState() {
    super.initState();
    _laporan = widget.laporan;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    if (_repo != repo) {
      _repo = repo;
      _muatInfoTambahan();
    }
  }

  Future<void> _muatInfoTambahan() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;

    setState(() {
      _sedangMemuatInfo = true;
      _errorInfo = null;
    });

    try {
      final Profile? pelapor = await repo.profil(_laporan.pelaporId);
      final List<ReportStatusLog> logs = await repo.statusLog(_laporan.id);
      if (!mounted) return;
      setState(() {
        _namaPelapor = pelapor?.nama;
        _riwayatStatus = logs;
        _sedangMemuatInfo = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _errorInfo = 'Sebagian riwayat tidak dapat dimuat.';
        _sedangMemuatInfo = false;
      });
    }
  }

  bool get _adalahPetugas => widget.peranPengguna == UserRole.petugas;

  /// Status progres berikutnya (selain Ditolak) yang diizinkan oleh [canTransition].
  ReportStatus? get _statusBerikutnya {
    for (final ReportStatus kandidat in nextStatuses(_laporan.status)) {
      if (kandidat != ReportStatus.ditolak &&
          canTransition(_laporan.status, kandidat)) {
        return kandidat;
      }
    }
    return null;
  }

  bool get _bisaTolak =>
      _adalahPetugas && canTransition(_laporan.status, ReportStatus.ditolak);

  String _labelTombolStatus(ReportStatus tujuan) => switch (tujuan) {
    ReportStatus.diverifikasi => 'Verifikasi',
    ReportStatus.diangkut => 'Tandai Diangkut',
    ReportStatus.selesai => 'Tandai Selesai',
    ReportStatus.dilaporkan || ReportStatus.ditolak => statusLabel(tujuan),
  };

  Future<void> _ubahStatus(ReportStatus tujuan, {String? catatan}) async {
    if (!canTransition(_laporan.status, tujuan)) {
      _tampilkanPesan(
        'Perubahan status dari ${statusLabel(_laporan.status)} '
        'ke ${statusLabel(tujuan)} tidak diizinkan.',
        error: true,
      );
      return;
    }

    final SaberRepository? repo = _repo;
    if (repo == null) return;

    setState(() => _sedangMemprosesAksi = true);

    try {
      final Report terbaru = await repo.ubahStatus(
        _laporan.id,
        tujuan,
        catatan: catatan,
      );
      if (!mounted) return;
      setState(() {
        _laporan = terbaru;
        _sedangMemprosesAksi = false;
      });
      widget.onStatusBerubah?.call(terbaru);
      await _muatInfoTambahan();
      if (!mounted) return;
      _tampilkanPesan('Status laporan diperbarui menjadi ${statusLabel(tujuan)}.');
    } on InvalidStatusTransitionException catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemprosesAksi = false);
      _tampilkanPesan(
        'Perubahan status dari ${statusLabel(e.dari)} ke ${statusLabel(e.ke)} '
        'ditolak oleh sistem.',
        error: true,
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemprosesAksi = false);
      _tampilkanPesan(_petakanErrorServer(e), error: true);
    }
  }

  String _petakanErrorServer(Exception error) {
    final String mentah = error.toString().toLowerCase();
    if (mentah.contains('loncat') || mentah.contains('transition')) {
      return 'Perubahan status tidak sesuai urutan dan ditolak oleh server.';
    }
    if (mentah.contains('42501') || mentah.contains('permission')) {
      return 'Anda tidak memiliki izin petugas untuk mengubah status laporan.';
    }
    return 'Gagal memperbarui status laporan. Periksa koneksi lalu coba lagi.';
  }

  Future<void> _konfirmasiTolak() async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    String alasan = '';

    final String? hasil = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Tolak Laporan'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Laporan yang ditolak tidak dapat diproses lagi. '
                  'Tuliskan alasan penolakan untuk pelapor.',
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.md),
                TextFormField(
                  maxLines: 3,
                  autofocus: true,
                  onChanged: (String value) => alasan = value,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Foto bukan sampah liar / lokasi tidak jelas',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Alasan penolakan wajib diisi.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SaberColors.statusTerlambat,
                minimumSize: const Size(110, 44),
              ),
              onPressed: () {
                if (formKey.currentState?.validate() == true) {
                  Navigator.of(dialogContext).pop(alasan.trim());
                }
              },
              child: const Text('Tolak'),
            ),
          ],
        );
      },
    );

    if (hasil != null && hasil.isNotEmpty) {
      await _ubahStatus(ReportStatus.ditolak, catatan: hasil);
    }
  }

  void _tampilkanPesan(String pesan, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? SaberColors.statusTerlambat : SaberColors.primaryDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String keteranganTampil = _laporan.keterangan.trim().isEmpty
        ? 'Tidak ada keterangan dari pelapor.'
        : _laporan.keterangan.trim();
    final String pelaporTampil = (_namaPelapor != null && _namaPelapor!.trim().isNotEmpty)
        ? _namaPelapor!.trim()
        : (_laporan.pelaporId.trim().isEmpty ? 'Warga' : _laporan.pelaporId);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          Navigator.of(context).pop(_laporan);
        }
      },
      child: Scaffold(
        backgroundColor: SaberColors.surface,
        bottomNavigationBar:
            _adalahPetugas && (_statusBerikutnya != null || _bisaTolak)
            ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    SaberSpacing.pageMargin,
                    SaberSpacing.md,
                    SaberSpacing.pageMargin,
                    SaberSpacing.lg,
                  ),
                  decoration: const BoxDecoration(
                    color: SaberColors.surface,
                    border: Border(top: BorderSide(color: SaberColors.border)),
                  ),
                  child: Row(
                    children: [
                      if (_bisaTolak)
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                _sedangMemprosesAksi ? null : _konfirmasiTolak,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SaberColors.statusTerlambat,
                              side: const BorderSide(
                                color: SaberColors.statusTerlambat,
                                width: 1.5,
                              ),
                            ),
                            child: const Text('Tolak'),
                          ),
                        ),
                      if (_bisaTolak && _statusBerikutnya != null)
                        const SizedBox(width: SaberSpacing.md),
                      if (_statusBerikutnya != null)
                        Expanded(
                          child: SaberPrimaryButton(
                            label: _sedangMemprosesAksi
                                ? 'Memproses...'
                                : _labelTombolStatus(_statusBerikutnya!),
                            onPressed: _sedangMemprosesAksi
                                ? null
                                : () => _ubahStatus(_statusBerikutnya!),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : null,
        body: Column(
          children: [
            SaberPageHeader(
              judul: 'Detail Laporan',
              subjudul: nomorTiket(_laporan.id),
              mono: true,
              leading: SaberHeaderIconButton(
                ikon: Icons.chevron_left,
                onPressed: () => Navigator.of(context).pop(_laporan),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.lg,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  _FotoLaporanCard(fotoUrl: _laporan.fotoUrl),
                  const SizedBox(height: SaberSpacing.lg),
                  AiSaranCard(
                    aiLabel: _laporan.aiLabel,
                    aiSkor: _laporan.aiSkor,
                  ),
                  const SizedBox(height: SaberSpacing.lg),
                  Row(
                    children: [
                      SaberStatusBadge(
                        label: statusLabel(_laporan.status),
                        color: statusColor(_laporan.status),
                      ),
                      const SizedBox(width: SaberSpacing.sm),
                      Expanded(
                        child: Text(
                          statusHint(_laporan.status),
                          style: SaberTypography.labelSm.copyWith(
                            color: SaberColors.textVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SaberSpacing.lg),
                  _InfoKartu(
                    children: [
                      _InfoBaris(
                        ikon: Icons.person_outline,
                        label: 'Pelapor',
                        nilai: pelaporTampil,
                      ),
                      const Divider(height: SaberSpacing.xl, color: SaberColors.border),
                      _InfoBaris(
                        ikon: Icons.schedule_outlined,
                        label: 'Dilaporkan pada',
                        nilai: formatTanggalJam(_laporan.dibuatPada),
                      ),
                      const Divider(height: SaberSpacing.xl, color: SaberColors.border),
                      _InfoBaris(
                        ikon: Icons.location_on_outlined,
                        label: 'Lokasi',
                        nilai: _laporan.alamat != null && _laporan.alamat!.trim().isNotEmpty
                            ? '${_laporan.alamat!.trim()}\n${_laporan.lat.toStringAsFixed(5)}, ${_laporan.lon.toStringAsFixed(5)}'
                            : '${_laporan.lat.toStringAsFixed(5)}, ${_laporan.lon.toStringAsFixed(5)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: SaberSpacing.lg),
                  _InfoKartu(
                    children: [
                      Text(
                        'Keterangan',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.xs),
                      Text(
                        keteranganTampil,
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SaberSpacing.lg),
                  // Slot saran AI — diisi detailnya di T39.
                  _SlotSaranAi(
                    aiLabel: _laporan.aiLabel,
                    aiSkor: _laporan.aiSkor,
                  ),
                  const SizedBox(height: SaberSpacing.lg),
                  _BagianRiwayatStatus(
                    sedangMemuat: _sedangMemuatInfo,
                    errorInfo: _errorInfo,
                    riwayat: _riwayatStatus,
                    onCobaLagi: _muatInfoTambahan,
                  ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoLaporanCard extends StatelessWidget {
  const _FotoLaporanCard({required this.fotoUrl});

  final String? fotoUrl;

  @override
  Widget build(BuildContext context) {
    final String? url = fotoUrl?.trim();
    if (url == null || url.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SaberColors.primaryTint,
          borderRadius: BorderRadius.circular(SaberRadius.md),
          border: Border.all(color: SaberColors.border),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SaberPhotoPlaceholder(size: 72),
            SizedBox(height: SaberSpacing.sm),
            Text('Foto belum tersedia'),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(SaberRadius.md),
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? progress,
          ) {
            if (progress == null) return child;
            return Container(
              color: SaberColors.primaryTint,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(color: SaberColors.primary),
            );
          },
          errorBuilder: (_, __, ___) => Container(
            color: SaberColors.primaryTint,
            alignment: Alignment.center,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 40,
                  color: SaberColors.textSecondary,
                ),
                SizedBox(height: SaberSpacing.xs),
                Text('Foto gagal dimuat'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoKartu extends StatelessWidget {
  const _InfoKartu({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoBaris extends StatelessWidget {
  const _InfoBaris({
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 20, color: SaberColors.primary),
        const SizedBox(width: SaberSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SlotSaranAi extends StatelessWidget {
  const _SlotSaranAi({
    required this.aiLabel,
    required this.aiSkor,
  });

  final String? aiLabel;
  final double? aiSkor;

  @override
  Widget build(BuildContext context) {
    final bool adaSaran = aiLabel != null && aiLabel!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.md),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, color: SaberColors.accent),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Text(
              adaSaran
                  ? 'Saran AI: $aiLabel${aiSkor != null ? ' (${(aiSkor! * 100).toStringAsFixed(0)}%)' : ''}'
                  : 'Saran AI belum tersedia',
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BagianRiwayatStatus extends StatelessWidget {
  const _BagianRiwayatStatus({
    required this.sedangMemuat,
    required this.errorInfo,
    required this.riwayat,
    required this.onCobaLagi,
  });

  final bool sedangMemuat;
  final String? errorInfo;
  final List<ReportStatusLog> riwayat;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return _InfoKartu(
      children: [
        Text(
          'Riwayat Perubahan Status',
          style: SaberTypography.titleMd.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textPrimary,
          ),
        ),
        const SizedBox(height: SaberSpacing.sm),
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
        else if (riwayat.isEmpty)
          Text(
            'Belum ada perubahan status.',
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.textSecondary,
            ),
          )
        else
          ...riwayat.map(
            (ReportStatusLog log) => Padding(
              padding: const EdgeInsets.only(top: SaberSpacing.xs),
              child: Text(
                '${statusLabel(log.dariStatus)} → ${statusLabel(log.keStatus)} · ${formatTanggalJam(log.waktu)}',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
