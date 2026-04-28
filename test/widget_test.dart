import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:worknow/app/app.dart';
import 'package:worknow/core/config/app_config.dart';

void main() {
  testWidgets('shows app title and environment badge', (tester) async {
    const config = AppConfig(
      environment: AppEnvironment.dev,
      apiBaseUrl: 'https://api-dev.worknow.local',
      enableVerboseLogs: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
        ],
        child: const WorkNowApp(),
      ),
    );

    await tester.pump();

    expect(find.text('WorkNow'), findsOneWidget);
    expect(find.text('ENV: DEV'), findsOneWidget);
  });
}
