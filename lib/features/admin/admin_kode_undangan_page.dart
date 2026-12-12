import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';

import '../../data/repository_scope.dart';
import '../../domain/invite_code.dart';

/// Halaman Admin Web: Pengelolaan Kode Undangan (T34).
class AdminKodeUndanganPage extends StatefulWidget {
  const AdminKodeUndanganPage({super.key});

  @override
  State<AdminKodeUndanganPage> createState() => _AdminKodeUndanganPageState();
}

class _AdminKodeUndanganPageState extends State<AdminKodeUndanganPage> {
  bool _isLoading = false;
  String? _error;
  List<InviteCode> _kodeList = [];
  String? _newlyCreatedCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadCodes();
  }

  Future<void> _loadCodes() async {
    final repo = SaberScope.of(context);
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Mengambil daftar kode undangan dari repository (mendukung Supabase / Fake Repo)
      final List<InviteCode> codes = await repo.daftarKodeUndangan();
      setState(() {
        _kodeList = codes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _buatKodeBaru() async {
    final repo = SaberScope.of(context);
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Pembuatan melalui fungsi DB / RPC sesuai aturan T34
      final String newCode = await repo.buatKodeUndangan(
        masaBerlaku: masaBerlakuKodeUndangan,
      );
      setState(() {
        _newlyCreatedCode = newCode;
        _isLoading = false;
      });
      _loadCodes();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kode undangan berhasil dibuat: $newCode')),
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Padding(
        padding: const EdgeInsets.all(SaberSpacing.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SaberPageHeader(
                  judul: 'Kelola Kode Undangan',
                  subjudul: 'Buat dan pantau status kode undangan sekali pakai untuk petugas baru',
                ),
                FilledButton.icon(
                  onPressed: _buatKodeBaru,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Buat Kode Baru'),
                  style: FilledButton.styleFrom(
                    backgroundColor: SaberColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.md),
            if (_newlyCreatedCode != null) ...[
              Container(
                padding: const EdgeInsets.all(SaberSpacing.md),
                decoration: BoxDecoration(
                  color: SaberColors.primaryTint,
                  borderRadius: BorderRadius.circular(SaberRadius.md),
                  border: Border.all(color: SaberColors.primary),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: SaberColors.primaryDark),
                    const SizedBox(width: SaberSpacing.md),
                    Expanded(
                      child: Text(
                        'Kode Baru Dibuat: $_newlyCreatedCode',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: SaberColors.primaryDark),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, color: SaberColors.primaryDark),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _newlyCreatedCode!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Kode berhasil disalin ke clipboard!')),
                        );
                      },
                      tooltip: 'Salin Kode',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SaberSpacing.md),
            ],
            Expanded(
              child: _isLoading && _kodeList.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null && _kodeList.isEmpty
                      ? SaberEmptyState(
                          judul: 'Gagal memuat data',
                          deskripsi: _error!,
                          ikon: Icons.error_outline,
                        )
                      : _kodeList.isEmpty
                          ? const SaberEmptyState(
                              judul: 'Belum ada kode undangan',
                              deskripsi: 'Klik tombol "Buat Kode Baru" di atas untuk menerbitkan kode.',
                              ikon: Icons.vpn_key_outlined,
                            )
                          : ListView.separated(
                              itemCount: _kodeList.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final InviteCode code = _kodeList[index];
                                final bool isTerpakai = isKodeUndanganTerpakai(dipakaiPada: code.dipakaiPada);
                                final bool isKedaluwarsa = isKodeUndanganKedaluwarsa(kedaluwarsaPada: code.kedaluwarsaPada, now: now);

                                String statusLabel = 'Aktif';
                                Color statusColor = Colors.green;
                                if (isTerpakai) {
                                  statusLabel = 'Terpakai';
                                  statusColor = Colors.blue;
                                } else if (isKedaluwarsa) {
                                  statusLabel = 'Kedaluwarsa';
                                  statusColor = Colors.grey;
                                }

                                return ListTile(
                                  title: Row(
                                    children: [
                                      Text(
                                        code.kode,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: statusColor),
                                        ),
                                        child: Text(
                                          statusLabel,
                                          style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    'Kedaluwarsa: ${code.kedaluwarsaPada.toLocal()}'
                                    '${code.dipakaiOleh != null ? ' • Dipakai oleh: ${code.dipakaiOleh}' : ''}',
                                    style: const TextStyle(fontSize: 13, color: SaberColors.textSecondary),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.copy, size: 20),
                                    onPressed: () {
                                      Clipboard.setData(ClipboardData(text: code.kode));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Kode ${code.kode} disalin!')),
                                      );
                                    },
                                    tooltip: 'Salin Kode',
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
