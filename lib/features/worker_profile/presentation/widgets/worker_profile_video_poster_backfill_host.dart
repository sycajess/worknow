import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/worker_profile.dart';
import '../../data/services/worker_profile_video_poster_backfill_service.dart';

/// Runs once for the signed-in worker when showcase videos lack poster URLs.
class WorkerProfileVideoPosterBackfillHost extends ConsumerStatefulWidget {
  const WorkerProfileVideoPosterBackfillHost({
    required this.profile,
    required this.child,
    super.key,
  });

  final WorkerProfile profile;
  final Widget child;

  @override
  ConsumerState<WorkerProfileVideoPosterBackfillHost> createState() =>
      _WorkerProfileVideoPosterBackfillHostState();
}

class _WorkerProfileVideoPosterBackfillHostState
    extends ConsumerState<WorkerProfileVideoPosterBackfillHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref
            .read(workerProfileVideoPosterBackfillProvider)
            .backfillMissingPostersForProfile(widget.profile),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
