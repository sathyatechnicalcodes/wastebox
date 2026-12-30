/// API endpoints matching the Node.js Express backend in `../backend`.
///
/// The current Flutter app persists data locally with `shared_preferences` so
/// it runs offline on Android and Web without extra packages. To connect live
/// HTTP calls, run `flutter pub add http` in `Source-Code/` and wire these URLs
/// inside `WasteBoxService`.
abstract final class ApiConfig {
  static const String baseUrl = 'http://localhost:5000/api';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:5000/api';

  static const String health = '/health';
  static const String stats = '/stats';
  static const String bins = '/bins';
  static const String pickups = '/pickups';
}
