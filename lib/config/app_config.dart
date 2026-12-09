import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Galat saat konfigurasi lingkungan (.env) tidak lengkap atau tidak valid.
class AppConfigException implements Exception {
  const AppConfigException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Konfigurasi aplikasi yang membaca variabel lingkungan Supabase.
class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;

  /// Memvalidasi dan membangun [AppConfig] dari map variabel lingkungan.
  factory AppConfig.fromMap(Map<String, String> env) {
    final url = (env['SUPABASE_URL'] ?? '').trim();
    final anonKey = (env['SUPABASE_ANON_KEY'] ?? '').trim();

    if (url.isEmpty || anonKey.isEmpty) {
      throw const AppConfigException(
        'Konfigurasi SUPABASE_URL dan SUPABASE_ANON_KEY belum diisi. '
        'Salin .env.example menjadi .env lalu isi nilainya.',
      );
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      throw const AppConfigException(
        'SUPABASE_URL tidak valid. Gunakan URL http/https proyek Supabase Anda.',
      );
    }

    return AppConfig(supabaseUrl: url, supabaseAnonKey: anonKey);
  }

  /// Memuat konfigurasi dari `.env` (via flutter_dotenv) atau `--dart-define`.
  static Future<AppConfig> load({String fileName = '.env'}) async {
    try {
      await dotenv.load(fileName: fileName);
      return AppConfig.fromMap(dotenv.env);
    } on AppConfigException {
      rethrow;
    } catch (_) {
      const defineUrl = String.fromEnvironment('SUPABASE_URL');
      const defineKey = String.fromEnvironment('SUPABASE_ANON_KEY');
      if (defineUrl.isNotEmpty && defineKey.isNotEmpty) {
        return AppConfig.fromMap({
          'SUPABASE_URL': defineUrl,
          'SUPABASE_ANON_KEY': defineKey,
        });
      }
      throw const AppConfigException(
        'File .env tidak ditemukan atau belum didaftarkan di pubspec.yaml. '
        'Salin .env.example menjadi .env, isi SUPABASE_URL & SUPABASE_ANON_KEY, '
        'dan pastikan .env termuat.',
      );
    }
  }
}
