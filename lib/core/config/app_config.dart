import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironment { dev, staging, prod }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableVerboseLogs,
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableVerboseLogs;

  static AppConfig fromEnvironment() {
    const envValue = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api-dev.worknow.local',
    );
    const verboseLogs = bool.fromEnvironment('VERBOSE_LOGS', defaultValue: true);

    return AppConfig(
      environment: _parseEnvironment(envValue),
      apiBaseUrl: baseUrl,
      enableVerboseLogs: verboseLogs,
    );
  }

  static AppEnvironment _parseEnvironment(String raw) {
    switch (raw.toLowerCase()) {
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'staging':
        return AppEnvironment.staging;
      case 'dev':
      default:
        return AppEnvironment.dev;
    }
  }
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('AppConfig is overridden in main.dart'),
);
