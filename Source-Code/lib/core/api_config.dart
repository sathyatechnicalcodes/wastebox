/// API endpoints matching the Node.js + Express (+ MongoDB) backend in `../backend`.
///
/// Override the URL at build/run time using:
/// `flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api`
///
/// For Android emulator pointing to a local machine backend, use:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api`
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api',
  );

  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:5000/api';

  // System & Dashboard
  static const String health = '/health';
  static const String stats = '/stats';

  // Authentication
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Waste Categories, Items & Quizzes
  static const String categories = '/categories';
  static const String items = '/items';
  static const String quizzes = '/quizzes';
  static const String quizSubmit = '/quizzes/submit';
  static const String quizResults = '/quizzes/results';

  // Smart Bins & Pickups
  static const String bins = '/bins';
  static const String pickups = '/pickups';
}
