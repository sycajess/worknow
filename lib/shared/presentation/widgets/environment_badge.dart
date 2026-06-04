import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

class EnvironmentBadge extends ConsumerWidget {
  const EnvironmentBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);

    return Chip(
      label: Text('ENV: ${config.environment.name.toUpperCase()}'),
      avatar: const Icon(Icons.settings, size: 16),
    );
  }
}

