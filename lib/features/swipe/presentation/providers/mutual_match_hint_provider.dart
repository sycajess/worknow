import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mutual_match_hint_store.dart';

final mutualMatchHintStoreProvider = Provider<MutualMatchHintStore>(
  (ref) => MutualMatchHintStore(),
);
