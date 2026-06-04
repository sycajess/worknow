import 'dart:async';

import 'package:flutter/foundation.dart';

/// Periodic one-shot reads for web — avoids Firestore [Query.snapshots] ca9/b815.
Stream<T> firestorePollStream<T>({
  required Future<T> Function() poll,
  Duration interval = const Duration(seconds: 3),
}) {
  late final StreamController<T> controller;
  Timer? timer;

  Future<void> runPoll() async {
    try {
      final value = await poll();
      if (!controller.isClosed) {
        controller.add(value);
      }
    } catch (error, stackTrace) {
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }
  }

  controller = StreamController<T>(
    onListen: () {
      if (!kIsWeb) return;
      unawaited(runPoll());
      timer = Timer.periodic(interval, (_) => unawaited(runPoll()));
    },
    onCancel: () {
      timer?.cancel();
    },
  );
  return controller.stream;
}
