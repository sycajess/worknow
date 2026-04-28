import 'package:get_it/get_it.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';

final GetIt sl = GetIt.instance;

void setupServiceLocator(AppConfig config) {
  sl
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<AppLogger>(AppLogger.new);
}
