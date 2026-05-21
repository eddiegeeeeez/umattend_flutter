/// App-wide constants
class AppConstants {
  AppConstants._();

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String themeKey = 'theme_mode';

  // Pagination
  static const int defaultPageSize = 20;

  // Date formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy • hh:mm a';

  // Supabase table names
  static const String profilesTable = 'profiles';
  static const String eventsTable = 'events';
  static const String attendanceTable = 'attendance_records';

  // Auth domain restriction
  static const String allowedDomain = 'umindanao.edu.ph';

  // Route names
  static const String loginRoute = '/login';
  static const String eventsRoute = '/events';
  static const String eventDetailRoute = '/events/:id';
  static const String createEventRoute = '/events/create';
  static const String scannerRoute = '/scanner';
  static const String profileRoute = '/profile';
  static const String historyRoute = '/history';

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);

  // Validation
  static const int minTitleLength = 3;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;
}
