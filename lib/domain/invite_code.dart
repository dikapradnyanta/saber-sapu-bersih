/// Masa berlaku kode undangan petugas sejak diterbitkan.
const Duration masaBerlakuKodeUndangan = Duration(days: 7);

/// True kalau kode undangan sudah dipakai akun lain.
bool isKodeUndanganTerpakai({required DateTime? dipakaiPada}) => dipakaiPada != null;

/// True kalau kode undangan sudah melewati masa berlaku.
bool isKodeUndanganKedaluwarsa({
  required DateTime kedaluwarsaPada,
  required DateTime now,
}) => now.isAfter(kedaluwarsaPada);

/// True kalau kode undangan boleh dipakai: belum dipakai dan belum kedaluwarsa.
bool isKodeUndanganBisaDipakai({
  required DateTime kedaluwarsaPada,
  required DateTime? dipakaiPada,
  required DateTime now,
}) =>
    !isKodeUndanganTerpakai(dipakaiPada: dipakaiPada) &&
    !isKodeUndanganKedaluwarsa(kedaluwarsaPada: kedaluwarsaPada, now: now);
