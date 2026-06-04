import 'package:get_it/get_it.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';
import '../security/secure_token_store.dart';

final GetIt sl = GetIt.instance;

void setupServiceLocator(AppConfig config) {
  sl
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<AppLogger>(AppLogger.new)
    ..registerLazySingleton<SecureTokenStore>(SecureTokenStore.new);
}
