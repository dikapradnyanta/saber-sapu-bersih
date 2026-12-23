import 'auth_repository.dart';
import 'admin_repository.dart';
import 'kode_undangan_repository.dart';
import 'laporan_repository.dart';
import 'notifikasi_repository.dart';
import 'pengajuan_repository.dart';
import 'profil_repository.dart';

/// Lapisan akses data SaBer.
///
/// Semua layar memakai interface ini, bukan implementasi khusus. Ganti
/// sumber data cukup di `repository_factory.dart`.
///
/// Interface dipecah per domain di folder ini; [SaberRepository] menggabungkan
/// semuanya supaya layar cukup mengetuk satu tipe.
abstract interface class SaberRepository
    implements
        AuthRepository,
        ProfilRepository,
        LaporanRepository,
        PengajuanRepository,
        NotifikasiRepository,
        KodeUndanganRepository,
        AdminRepository {}
