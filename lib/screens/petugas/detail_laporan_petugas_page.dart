import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'bukti_selesai_petugas_page.dart';
import 'widgets/ai_saran_card.dart';
import 'widgets/bagian_riwayat_status.dart';
import 'widgets/foto_laporan_card.dart';
import 'widgets/info_kartu.dart';
import 'widgets/slot_saran_ai.dart';

/// Halaman detail tugas untuk panel petugas & warga (T20).
///
/// Mengikuti desain Stitch `Detail Tugas Petugas` untuk peran [UserRole.petugas]
/// (kartu info laporan dengan tombol Rute, 3 kartu pilihan `Tindakan Petugas`,
/// `Catatan Lapangan`, tombol `Simpan & Perbarui Status`, serta `Tolak Laporan`)
/// dan tetap mendukung tampilan read-only untuk [UserRole.warga].
class DetailLaporanPetugasPage extends StatefulWidget {
  const DetailLaporanPetugasPage({
    super.key,
    required this.laporan,
    this.peranPengguna = UserRole.petugas,
    this.onStatusBerubah,
  });

  final Report laporan;
  final UserRole peranPengguna;
  final ValueChanged<Report>? onStatusBerubah;

  @override
  State<DetailLaporanPetugasPage> createState() =>
      _DetailLaporanPetugasPageState();
}

class _DetailLaporanPetugasPageState extends State<DetailLaporanPetugasPage> {
  final TextEditingController _catatanController = TextEditingController();
  SaberRepository? _repo;
  late Report _laporan;

  bool _sedangMemuatInfo = true;
  bool _sedangMemprosesAksi = false;
  String? _errorInfo;
  String? _namaPelapor;
  List<ReportStatusLog> _riwayatStatus = const <ReportStatusLog>[];
  ReportStatus? _tindakanDipilih;

  @override
  void initState() {
    super.initState();
    _laporan = widget.laporan;
    _tindakanDipilih = _statusBerikutnya;
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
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

  void _terapkanKeStateGlobal(Report hasil) {
    try {
      context.read<SaberState>().terapkanOptimistik(hasil);
    } on ProviderNotFoundException {
      // Diabaikan saat halaman dibuka tanpa Provider<SaberState> (mis. di test).
    }
  }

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

  Future<void> _simpanTindakan() async {
    final ReportStatus? tujuan = _tindakanDipilih ?? _statusBerikutnya;
    if (tujuan == null) return;

    if (tujuan == ReportStatus.selesai) {
      final Report? hasil = await Navigator.of(context).push<Report>(
        MaterialPageRoute<Report>(
          builder: (_) => BuktiSelesaiPetugasPage(
            laporan: _laporan,
            catatanAwal: _catatanController.text.trim(),
          ),
        ),
      );
      if (hasil != null && mounted) {
        _catatanController.clear();
        setState(() {
          _laporan = hasil;
          _tindakanDipilih = _statusBerikutnya;
        });
        widget.onStatusBerubah?.call(hasil);
        _terapkanKeStateGlobal(hasil);
        await _muatInfoTambahan();
        if (!mounted) return;
        _tampilkanPesan('Tugas ditandai selesai.');
      }
      return;
    }

    final String catatan = _catatanController.text.trim();
    await _ubahStatus(tujuan, catatan: catatan.isEmpty ? null : catatan);
  }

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
      _catatanController.clear();
      setState(() {
        _laporan = terbaru;
        _tindakanDipilih = _statusBerikutnya;
        _sedangMemprosesAksi = false;
      });
      widget.onStatusBerubah?.call(terbaru);
      _terapkanKeStateGlobal(terbaru);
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
      _tampilkanPesan(
        _petakanErrorServer(e),
        error: true,
        aksi: SnackBarAction(
          label: 'Coba lagi',
          textColor: SaberColors.onPrimary,
          onPressed: () => _ubahStatus(tujuan, catatan: catatan),
        ),
      );
    }
  }

  Future<void> _cobaTutup() async {
    if (_sedangMemprosesAksi) return;
    final bool adaIsian =
        _adalahPetugas &&
        _statusBerikutnya != null &&
        _catatanController.text.trim().isNotEmpty;
    if (!adaIsian) {
      Navigator.of(context).pop(_laporan);
      return;
    }

    final bool? buang = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: Text(
          'Catatan lapangan yang sudah diisi belum disimpan.',
          style: SaberTypography.bodyMd.copyWith(
            color: SaberColors.textVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut mengisi'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: SaberColors.statusTerlambat,
              minimumSize: const Size(96, 40),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );

    if (buang == true && mounted) {
      Navigator.of(context).pop(_laporan);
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

  void _tampilkanPesan(
    String pesan, {
    bool error = false,
    SnackBarAction? aksi,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: error ? SaberColors.statusTerlambat : SaberColors.primaryDark,
        action: aksi,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String keteranganTampil = _laporan.keterangan.trim().isEmpty
        ? 'Tidak ada keterangan dari pelapor.'
        : _laporan.keterangan.trim();
    final String pelaporTampil =
        (_namaPelapor != null && _namaPelapor!.trim().isNotEmpty)
        ? _namaPelapor!.trim()
        : (_laporan.pelaporId.trim().isEmpty ? 'Warga' : _laporan.pelaporId);
    final String alamatTampil = _laporan.alamat != null &&
            _laporan.alamat!.trim().isNotEmpty
        ? _laporan.alamat!.trim()
        : 'Titik Laporan ${nomorTiket(_laporan.id)}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _cobaTutup();
        }
      },
      child: SaberScaffold(
        backgroundColor: SaberColors.surface,
        bottomNavigationBar:
            _adalahPetugas && (_statusBerikutnya != null || _bisaTolak)
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SaberSpacing.pageMargin,
                    SaberSpacing.sm,
                    SaberSpacing.pageMargin,
                    SaberSpacing.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_statusBerikutnya != null)
                        SaberPrimaryButton(
                          label: _sedangMemprosesAksi
                              ? 'Memproses...'
                              : 'Simpan & Perbarui Status',
                          onPressed:
                              _sedangMemprosesAksi ? null : _simpanTindakan,
                        ),
                      if (_bisaTolak) ...[
                        const SizedBox(height: SaberSpacing.xs),
                        TextButton(
                          onPressed:
                              _sedangMemprosesAksi ? null : _konfirmasiTolak,
                          style: TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: SaberColors.statusTerlambat,
                          ),
                          child: const Text(
                            'Tolak Laporan (Tidak Valid / Duplikat)',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            : null,
        body: Column(
          children: [
            SaberPageHeader(
              judul: _adalahPetugas
                  ? 'Tugas ${nomorTiket(_laporan.id)}'
                  : 'Detail Laporan',
              subjudul: _adalahPetugas
                  ? 'Verifikasi & Tindak Lanjut'
                  : nomorTiket(_laporan.id),
              mono: !_adalahPetugas,
              leading: SaberHeaderIconButton(
                ikon: Icons.chevron_left,
                onPressed: _cobaTutup,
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
                    if (_adalahPetugas) ...[
                      _KartuInfoTugasPetugas(
                        laporan: _laporan,
                        alamatTampil: alamatTampil,
                        pelaporTampil: pelaporTampil,
                        onRute: () => _tampilkanPesan(
                          'Koordinat tujuan: ${_laporan.lat.toStringAsFixed(5)}, ${_laporan.lon.toStringAsFixed(5)}',
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                    ],
                    FotoLaporanCard(fotoUrl: _laporan.fotoUrl),
                    const SizedBox(height: SaberSpacing.lg),
                    if (_adalahPetugas) ...[
                      AiSaranCard(
                        aiLabel: _laporan.aiLabel,
                        aiSkor: _laporan.aiSkor,
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                    ],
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
                    if (!_adalahPetugas) ...[
                      InfoKartu(
                        children: [
                          InfoBaris(
                            ikon: Icons.person_outline,
                            label: 'Pelapor',
                            nilai: pelaporTampil,
                          ),
                          const Divider(
                            height: SaberSpacing.xl,
                            color: SaberColors.border,
                          ),
                          InfoBaris(
                            ikon: Icons.schedule_outlined,
                            label: 'Dilaporkan pada',
                            nilai: formatTanggalJam(_laporan.dibuatPada),
                          ),
                          const Divider(
                            height: SaberSpacing.xl,
                            color: SaberColors.border,
                          ),
                          InfoBaris(
                            ikon: Icons.location_on_outlined,
                            label: 'Lokasi',
                            nilai: _laporan.alamat != null &&
                                    _laporan.alamat!.trim().isNotEmpty
                                ? '${_laporan.alamat!.trim()}\n${_laporan.lat.toStringAsFixed(5)}, ${_laporan.lon.toStringAsFixed(5)}'
                                : '${_laporan.lat.toStringAsFixed(5)}, ${_laporan.lon.toStringAsFixed(5)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                    ],
                    InfoKartu(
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
                    if (_adalahPetugas && _statusBerikutnya != null) ...[
                      const SizedBox(height: SaberSpacing.xl),
                      Text(
                        'Tindakan Petugas',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      _OpsiTindakanPetugas(
                        ikon: Icons.verified_outlined,
                        judul: 'Terima & Verifikasi Titik',
                        deskripsi: 'Titik valid dan siap dijadwalkan angkut',
                        terpilih:
                            _tindakanDipilih == ReportStatus.diverifikasi,
                        aktif: canTransition(
                          _laporan.status,
                          ReportStatus.diverifikasi,
                        ),
                        onTap: () => setState(
                          () => _tindakanDipilih = ReportStatus.diverifikasi,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      _OpsiTindakanPetugas(
                        ikon: Icons.local_shipping_outlined,
                        judul: 'Tandai Sedang Diangkut',
                        deskripsi: 'Armada sudah menuju lokasi',
                        terpilih: _tindakanDipilih == ReportStatus.diangkut,
                        aktif: canTransition(
                          _laporan.status,
                          ReportStatus.diangkut,
                        ),
                        onTap: () => setState(
                          () => _tindakanDipilih = ReportStatus.diangkut,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      _OpsiTindakanPetugas(
                        ikon: Icons.add_a_photo_outlined,
                        judul: 'Selesai & Unggah Bukti Bersih',
                        deskripsi:
                            'Kirim foto sesudah pembersihan (+10 poin warga)',
                        terpilih: _tindakanDipilih == ReportStatus.selesai,
                        aktif: canTransition(
                          _laporan.status,
                          ReportStatus.selesai,
                        ),
                        onTap: () => setState(
                          () => _tindakanDipilih = ReportStatus.selesai,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                      Text(
                        'Catatan Lapangan',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      TextField(
                        controller: _catatanController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText:
                              'Contoh: Akses gang sempit, perlu gerobak angkut...',
                          filled: true,
                          fillColor: SaberColors.surfaceContainer,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(SaberRadius.sm),
                            borderSide: const BorderSide(
                              color: SaberColors.border,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.lg),
                    if (_adalahPetugas) ...[
                      SlotSaranAi(
                        aiLabel: _laporan.aiLabel,
                        aiSkor: _laporan.aiSkor,
                      ),
                      const SizedBox(height: SaberSpacing.lg),
                    ],
                    BagianRiwayatStatus(
                      statusSaatIni: _laporan.status,
                      dibuatPada: _laporan.dibuatPada,
                      selesaiPada: _laporan.selesaiPada,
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

class _KartuInfoTugasPetugas extends StatelessWidget {
  const _KartuInfoTugasPetugas({
    required this.laporan,
    required this.alamatTampil,
    required this.pelaporTampil,
    required this.onRute,
  });

  final Report laporan;
  final String alamatTampil;
  final String pelaporTampil;
  final VoidCallback onRute;

  @override
  Widget build(BuildContext context) {
    final String kategori = laporan.jenisSampah?.trim().isNotEmpty == true
        ? laporan.jenisSampah!
        : 'Umum';

    return Container(
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: SaberColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alamatTampil,
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${laporan.lat.toStringAsFixed(5)}, ${laporan.lon.toStringAsFixed(5)}',
                  style: SaberTypography.monoMd.copyWith(
                    color: SaberColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pelapor: $pelaporTampil · ${formatWaktuRelatif(laporan.dibuatPada)}',
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SaberSpacing.lg,
              vertical: SaberSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: SaberColors.surfaceContainer,
              border: Border(top: BorderSide(color: SaberColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kategori,
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                      if (laporan.aiLabel != null &&
                          laporan.aiLabel!.trim().isNotEmpty)
                        Text(
                          laporan.aiSkor != null
                              ? '${laporan.aiLabel} (${(laporan.aiSkor! * 100).round()}%)'
                              : laporan.aiLabel!,
                          style: SaberTypography.labelSm.copyWith(
                            color: SaberColors.primaryDark,
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onRute,
                  icon: const Icon(Icons.directions, size: 16),
                  label: const Text('Rute'),
                  style: TextButton.styleFrom(
                    foregroundColor: SaberColors.primaryDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: SaberSpacing.sm,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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

class _OpsiTindakanPetugas extends StatelessWidget {
  const _OpsiTindakanPetugas({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.terpilih,
    required this.aktif,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final String deskripsi;
  final bool terpilih;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = terpilih
        ? SaberColors.primaryTint
        : SaberColors.surface;
    final Color border = terpilih
        ? SaberColors.primary
        : SaberColors.border;

    return Opacity(
      opacity: aktif ? 1.0 : 0.45,
      child: InkWell(
        onTap: aktif ? onTap : null,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        child: Container(
          padding: const EdgeInsets.all(SaberSpacing.md),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(SaberRadius.md),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(
                ikon,
                size: 20,
                color: terpilih
                    ? SaberColors.primaryDark
                    : SaberColors.textVariant,
              ),
              const SizedBox(width: SaberSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      judul,
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: terpilih
                            ? SaberColors.primaryDark
                            : SaberColors.textPrimary,
                      ),
                    ),
                    Text(
                      deskripsi,
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                terpilih
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: terpilih
                    ? SaberColors.primaryDark
                    : SaberColors.textVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
