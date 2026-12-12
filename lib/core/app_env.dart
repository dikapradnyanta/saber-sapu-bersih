import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Konfigurasi runtime, dibaca dari file `.env` (lihat `.env.example`).
///
/// Nilai dikosongkan bila `.env` belum ada supaya `flutter analyze` dan
/// `flutter test` tetap bisa jalan di mesin lain dan di CI.
class AppEnv {
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } on Exception {
      // .env belum ada; biarkan nilai kosong.
    }
  }

  static String get supabaseUrl => _nilai('SUPABASE_URL');
  static String get supabaseAnonKey => _nilai('SUPABASE_ANON_KEY');

  /// Nilai dari `.env`, atau kosong kalau `.env` belum dimuat.
  ///
  /// Aman dipanggil sebelum [load] selesai, supaya widget test dan analyze
  /// tidak gagal gara-gara file `.env` tidak ada.
  static String _nilai(String kunci) {
    try {
      return dotenv.env[kunci] ?? '';
    } catch (_) {
      return '';
    }
  }

  /// True kalau kredensial Supabase sudah terisi.
  ///
  /// Selama ini false, aplikasi memakai data in-memory dan tidak pernah
  /// menyentuh database.
  static bool get hasSupabase {
    final String url = supabaseUrl;
    final String key = supabaseAnonKey;
    // Nilai placeholder dari .env.example belum dianggap kredensial asli.
    return url.isNotEmpty && key.isNotEmpty && !url.contains('<') && !key.contains('<');
  }

  /// Isi data contoh (mode demo) ditampilkan kalau tidak ada Supabase.
  ///
  /// Matikan dengan `--dart-define=DEMO_MODE=false` untuk melihat tampilan
  /// layar dengan keadaan kosong.
  static bool get demoMode =>
      const bool.fromEnvironment('DEMO_MODE', defaultValue: true) && !hasSupabase;
}
