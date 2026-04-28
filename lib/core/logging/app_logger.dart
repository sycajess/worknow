import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../di/service_locator.dart';

class AppLogger {
  AppLogger()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 8,
            lineLength: 80,
          ),
        );

  final Logger _logger;

  void d(String message) => _logger.d(message);

  void i(String message) => _logger.i(message);

  void w(String message) => _logger.w(message);

  void e(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}

AppLogger get appLogger => sl<AppLogger>();

void configureGlobalErrorHandling() {
  FlutterError.onError = (details) {
    appLogger.e(
      details.exceptionAsString(),
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    appLogger.e(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };
}
