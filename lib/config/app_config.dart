/// Central place for app-wide configuration.
///
/// The backend URL can be overridden at build/run time without editing code:
///   flutter run --dart-define=BACKEND_BASE_URL=https://<your-app>.azurewebsites.net/api
class AppConfig {
  AppConfig._();

  static const String appName = 'PrepAI';
  static const String appVersion = '1.0.0';

  /// Azure Functions base URL (used from Phase 4 onward).
  /// 10.0.2.2 is how the Android emulator reaches your computer's localhost.
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://10.0.2.2:7071/api',
  );

  /// How long to wait for the backend before giving up (AI calls are slow).
  static const Duration apiTimeout = Duration(seconds: 180);
}
