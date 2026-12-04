/// Centralized API configuration loaded from `--dart-define` flags
/// with local development defaults (`http://localhost:8000`, compatible with
/// `adb reverse tcp:8000 tcp:8000` on physical Android devices).
class AppConfig {
  final String baseUrl;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;
  final int sendTimeoutMs;

  const AppConfig({
    required this.baseUrl,
    this.connectTimeoutMs = 15000,
    this.receiveTimeoutMs = 15000,
    this.sendTimeoutMs = 15000,
  });

  factory AppConfig.fromEnvironment() {
    const String envBaseUrl = String.fromEnvironment('API_BASE_URL');
    const int envConnectTimeout = int.fromEnvironment(
      'CONNECT_TIMEOUT_MS',
      defaultValue: 15000,
    );
    const int envReceiveTimeout = int.fromEnvironment(
      'RECEIVE_TIMEOUT_MS',
      defaultValue: 15000,
    );
    const int envSendTimeout = int.fromEnvironment(
      'SEND_TIMEOUT_MS',
      defaultValue: 15000,
    );

    String resolvedBaseUrl = envBaseUrl.trim();
    if (resolvedBaseUrl.isEmpty) {
      resolvedBaseUrl = 'http://10.105.147.129:8000';
    }

    return AppConfig(
      baseUrl: resolvedBaseUrl,
      connectTimeoutMs: envConnectTimeout,
      receiveTimeoutMs: envReceiveTimeout,
      sendTimeoutMs: envSendTimeout,
    );
  }
}
