import 'package:saber/models.dart';

/// Data yang dipakai dashboard.
class DashboardData {
  const DashboardData({
    required this.laporan,
    required this.pengajuan,
    required this.kode,
  });

  final List<Report> laporan;
  final List<PetugasApplication> pengajuan;
  final List<InviteCode> kode;
}
