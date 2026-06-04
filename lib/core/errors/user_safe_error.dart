import '../logging/app_logger.dart';

/// Logs technical error details for developers and returns a user-safe message.
String userSafeErrorMessage({
  required String fallbackMessage,
  required String context,
  Object? error,
  StackTrace? stackTrace,
}) {
  if (error != null || stackTrace != null) {
    appLogger.e(
      '[$context] $fallbackMessage',
      error: error,
      stackTrace: stackTrace,
    );
  } else {
    appLogger.w('[$context] $fallbackMessage');
  }
  return fallbackMessage;
}

