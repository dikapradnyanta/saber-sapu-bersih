-- Realtime untuk peta petugas: laporan dan log status perlu masuk publication
-- supabase_realtime supaya perubahan status langsung diterima aplikasi.
--
-- RLS sudah ada (reports_baca, log_baca untuk role authenticated), jadi
-- realtime hanya mengirim baris yang boleh dibaca pengguna.

alter publication supabase_realtime add table reports;
alter publication supabase_realtime add table report_status_log;
