/// Status lifecycle laporan sampah liar.
enum ReportStatus {
  dilaporkan,
  diverifikasi,
  diangkut,
  selesai,
  ditolak,
}

/// Label status yang tampil di layar.
const Map<ReportStatus, String> reportStatusLabels = {
  ReportStatus.dilaporkan: 'Dilaporkan',
  ReportStatus.diverifikasi: 'Diverifikasi',
  ReportStatus.diangkut: 'Diangkut',
  ReportStatus.selesai: 'Selesai',
  ReportStatus.ditolak: 'Ditolak',
};

/// Status tujuan yang boleh dipilih untuk setiap status saat ini.
///
/// Urutan wajib Dilaporkan -> Diverifikasi -> Diangkut -> Selesai.
/// Ditolak boleh terjadi pada tahap aktif mana pun, dan setelah itu status
/// tidak bisa berubah lagi.
const Map<ReportStatus, Set<ReportStatus>> _nextStatuses = {
  ReportStatus.dilaporkan: {ReportStatus.diverifikasi, ReportStatus.ditolak},
  ReportStatus.diverifikasi: {ReportStatus.diangkut, ReportStatus.ditolak},
  ReportStatus.diangkut: {ReportStatus.selesai, ReportStatus.ditolak},
  ReportStatus.selesai: {},
  ReportStatus.ditolak: {},
};

/// Status tujuan yang boleh dipilih dari [from].
Set<ReportStatus> nextStatuses(ReportStatus from) => _nextStatuses[from]!;

/// True kalau perpindahan status dari [from] ke [to] diizinkan.
bool canTransition(ReportStatus from, ReportStatus to) =>
    _nextStatuses[from]!.contains(to);

/// True untuk status akhir: tidak ada perubahan status lagi.
bool isTerminalStatus(ReportStatus status) =>
    status == ReportStatus.selesai || status == ReportStatus.ditolak;
