import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';

import '../../data/repository_scope.dart';

/// Halaman Admin Web: Peninjauan Pengajuan Petugas (T35).
class AdminPengajuanPetugasPage extends StatefulWidget {
  const AdminPengajuanPetugasPage({super.key});

  @override
  State<AdminPengajuanPetugasPage> createState() => _AdminPengajuanPetugasPageState();
}

class _AdminPengajuanPetugasPageState extends State<AdminPengajuanPetugasPage> {
  bool _isLoading = false;
  String? _error;
  List<PetugasApplication> _pengajuanList = [];
  PengajuanStatus? _filterStatus;
  PetugasApplication? _selectedPengajuan;
  final TextEditingController _catatanController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadPengajuan();
  }

  Future<void> _loadPengajuan() async {
    final repo = SaberScope.of(context);
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final List<PetugasApplication> daftar = await repo.daftarPengajuanPetugas();
      setState(() {
        _pengajuanList = daftar;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _prosesPengajuan(PetugasApplication item, PengajuanStatus keputusan) async {
    final repo = SaberScope.of(context);
    final String catatan = _catatanController.text.trim();

    setState(() => _isLoading = true);

    try {
      await repo.prosesPengajuanPetugas(
        pengajuanId: item.id,
        status: keputusan,
        catatanAdmin: catatan.isNotEmpty ? catatan : null,
      );

      _catatanController.clear();
      setState(() {
        _selectedPengajuan = null;
      });
      await _loadPengajuan();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pengajuan berhasil ${ keputusan == PengajuanStatus.disetujui ? 'disetujui' : 'ditolak' }')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memproses: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filterStatus == null
        ? _pengajuanList
        : _pengajuanList.where((p) => p.status == _filterStatus).toList();

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Row(
        children: [
          // Daftar Pengajuan di Kiri
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SaberPageHeader(
                    judul: 'Pengajuan Petugas',
                    subjudul: 'Tinjau dan setujui atau tolak permohonan pendaftaran petugas baru',
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  // Filter Status
                  Row(
                    children: [
                      _FilterChip(
                        label: 'Semua',
                        isSelected: _filterStatus == null,
                        onTap: () => setState(() => _filterStatus = null),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Menunggu',
                        isSelected: _filterStatus == PengajuanStatus.menunggu,
                        onTap: () => setState(() => _filterStatus = PengajuanStatus.menunggu),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Disetujui',
                        isSelected: _filterStatus == PengajuanStatus.disetujui,
                        onTap: () => setState(() => _filterStatus = PengajuanStatus.disetujui),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Ditolak',
                        isSelected: _filterStatus == PengajuanStatus.ditolak,
                        onTap: () => setState(() => _filterStatus = PengajuanStatus.ditolak),
                      ),
                    ],
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  Expanded(
                    child: _isLoading && _pengajuanList.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null && _pengajuanList.isEmpty
                            ? SaberEmptyState(judul: 'Gagal memuat', deskripsi: _error!, ikon: Icons.error)
                            : filteredList.isEmpty
                                ? const SaberEmptyState(
                                    judul: 'Tidak ada pengajuan',
                                    deskripsi: 'Belum ada pengajuan petugas dengan filter ini.',
                                    ikon: Icons.inbox_outlined,
                                  )
                                : ListView.separated(
                                    itemCount: filteredList.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final p = filteredList[index];
                                      final isSelected = _selectedPengajuan?.id == p.id;

                                      Color statusColor = Colors.orange;
                                      if (p.status == PengajuanStatus.disetujui) statusColor = Colors.green;
                                      if (p.status == PengajuanStatus.ditolak) statusColor = Colors.red;

                                      return ListTile(
                                        selected: isSelected,
                                        selectedTileColor: SaberColors.primary.withValues(alpha: 0.08),
                                        onTap: () => setState(() {
                                          _selectedPengajuan = p;
                                          _catatanController.text = p.catatanAdmin ?? '';
                                        }),
                                        title: Text(
                                          p.namaLengkap,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text('${p.instansi} • Telp: ${p.noHp}'),
                                        trailing: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: statusColor),
                                          ),
                                          child: Text(
                                            pengajuanStatusLabels[p.status] ?? p.status.name,
                                            style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: SaberColors.border),
          // Detail & Aksi di Kanan
          Expanded(
            flex: 2,
            child: _selectedPengajuan == null
                ? const Center(
                    child: Text(
                      'Pilih pengajuan di samping\nuntuk melihat detail.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: SaberColors.textSecondary),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                    child: ListView(
                      children: [
                        Text(
                          'Detail Pemohon',
                          style: SaberTypography.titleLg.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: SaberSpacing.md),
                        _DetailRow(label: 'Nama Lengkap', value: _selectedPengajuan!.namaLengkap),
                        _DetailRow(label: 'Instansi', value: _selectedPengajuan!.instansi),
                        _DetailRow(label: 'No. HP', value: _selectedPengajuan!.noHp),
                        _DetailRow(label: 'No. Identitas', value: _selectedPengajuan!.noIdentitas),
                        _DetailRow(label: 'Alasan', value: _selectedPengajuan!.alasan),
                        const SizedBox(height: SaberSpacing.md),
                        const Text('Dokumen Pendukung:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _selectedPengajuan!.dokumenUrl != null
                            ? Container(
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(SaberRadius.md),
                                  image: DecorationImage(
                                    image: NetworkImage(_selectedPengajuan!.dokumenUrl!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            : const Text('Tidak ada dokumen yang dilampirkan.', style: TextStyle(color: SaberColors.textSecondary)),
                        const SizedBox(height: SaberSpacing.lg),
                        if (_selectedPengajuan!.status == PengajuanStatus.menunggu) ...[
                          TextField(
                            controller: _catatanController,
                            decoration: const InputDecoration(
                              labelText: 'Catatan Admin (Opsional untuk tolak/setuju)',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: SaberSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _prosesPengajuan(
                                    _selectedPengajuan!,
                                    PengajuanStatus.ditolak,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SaberColors.statusDitolak,
                                  ),
                                  child: const Text('Tolak'),
                                ),
                              ),
                              const SizedBox(width: SaberSpacing.md),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _prosesPengajuan(
                                    _selectedPengajuan!,
                                    PengajuanStatus.disetujui,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SaberColors.primary,
                                  ),
                                  child: const Text('Setujui'),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(SaberSpacing.md),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(SaberRadius.md),
                            ),
                            child: Text(
                              'Pengajuan ini sudah diproses (${pengajuanStatusLabels[_selectedPengajuan!.status]}). Tidak dapat diubah kembali.',
                              style: const TextStyle(fontWeight: FontWeight.w500, color: SaberColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: SaberColors.primary,
      labelStyle: TextStyle(color: isSelected ? Colors.white : SaberColors.textPrimary),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(color: SaberColors.textSecondary))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
