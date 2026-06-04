import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_launch_store.dart';

final appLaunchStoreProvider = Provider<AppLaunchStore>(
  (ref) => AppLaunchStore(),
);
