/// Single source of truth for server / device addresses.
///
/// Values are injected from the root `.env` file at build time via:
///   flutter run --dart-define-from-file=../.env
///
/// To change the server IP, edit **only** `D:\IOT\bongdenv2\.env`:
///   SERVER_IP=192.168.137.1
///   BACKEND_PORT=3000
class AppConfig {
  AppConfig._();

  static const String serverIp = String.fromEnvironment('SERVER_IP');

  static const String backendPort = String.fromEnvironment('BACKEND_PORT');

  /// Backend server base URL (without /api).
  static const String serverBaseUrl = 'http://$serverIp:$backendPort';

  /// Backend API base URL.
  static const String apiBaseUrl = 'http://$serverIp:$backendPort/api';

  /// Default ESP32 host (fallback — real IP is resolved from backend after provisioning).
  static const String esp32Host = serverIp;

  static String get startupBanner {
    final resolvedServerIp = serverIp.isEmpty ? 'NOT_SET' : serverIp;
    final resolvedBackendPort = backendPort.isEmpty ? 'NOT_SET' : backendPort;
    final hasInjectedConfig = serverIp.isNotEmpty && backendPort.isNotEmpty;
    return [
      '========================================',
      'SMART HOME APP STARTUP CONFIG',
      'SERVER IP   : $resolvedServerIp',
      'BACKEND PORT: $resolvedBackendPort',
      'API BASE URL : $apiBaseUrl',
      if (!hasInjectedConfig)
        'CONFIG WARN : run via run_app.cmd or flutter run --dart-define-from-file=../.env',
      '========================================',
    ].join('\n');
  }
}
