import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized app configuration loaded from .env file
class AppConfig {
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://your-project.supabase.co';

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static String get googleWebClientId =>
      dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '';

  /// API request timeout
  static const Duration requestTimeout = Duration(seconds: 30);

  /// Pagination defaults
  static const int defaultPageSize = 20;

  /// App info
  static const String appName = 'UMAttend';
  static const String appVersion = '2.0.0';
}
