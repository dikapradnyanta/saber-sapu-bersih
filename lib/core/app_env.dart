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

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
}
