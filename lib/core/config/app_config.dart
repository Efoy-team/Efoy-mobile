/// Centralized environment and network configuration.
abstract final class AppConfig {
  /// Base URL for the Efoy REST API.
  ///
  /// Note: A physical phone cannot reach `localhost` on your computer.
  /// When testing on a real device, pass your computer's LAN IP or hosted URL:
  /// `--dart-define=API_BASE_URL=http://<LAN_IP>:3000/api/v1`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  // MOCK-ONLY: remove when real API is connected
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);
}
