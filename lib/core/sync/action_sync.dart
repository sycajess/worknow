import 'dart:async';
import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ActionSyncState {
  const ActionSyncState({
    this.pendingCount = 0,
    this.failedCount = 0,
    this.isSyncing = false,
    this.lastError,
  });

  final int pendingCount;
  final int failedCount;
  final bool isSyncing;
  final String? lastError;

  ActionSyncState copyWith({
    int? pendingCount,
    int? failedCount,
    bool? isSyncing,
    String? lastError,
  }) {
    return ActionSyncState(
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
      isSyncing: isSyncing ?? this.isSyncing,
      lastError: lastError,
    );
  }
}

typedef QueuedAction = Future<void> Function();

class _QueueItem {
  const _QueueItem({
    required this.label,
    required this.action,
  });

  final String label;
  final QueuedAction action;
}

class ActionSyncController extends StateNotifier<ActionSyncState> {
  ActionSyncController() : super(const ActionSyncState());

  final Queue<_QueueItem> _pending = Queue<_QueueItem>();
  final Queue<_QueueItem> _failed = Queue<_QueueItem>();
  bool _running = false;

  Future<T> runWithRetry<T>(
    Future<T> Function() operation, {
    int maxAttempts = 3,
    Duration baseDelay = const Duration(milliseconds: 350),
  }) async {
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        return await operation();
      } catch (error) {
        final retryable = _isRetryable(error);
        if (!retryable || attempt >= maxAttempts) rethrow;
        await Future<void>.delayed(baseDelay * attempt);
      }
    }
  }

  Future<void> enqueue({
    required String label,
    required QueuedAction action,
  }) async {
    _pending.add(_QueueItem(label: label, action: action));
    state = state.copyWith(pendingCount: _pending.length);
    await _drainQueue();
  }

  Future<void> retryFailed() async {
    while (_failed.isNotEmpty) {
      _pending.add(_failed.removeFirst());
    }
    state = state.copyWith(
      pendingCount: _pending.length,
      failedCount: _failed.length,
    );
    await _drainQueue();
  }

  Future<void> _drainQueue() async {
    if (_running) return;
    _running = true;
    state = state.copyWith(isSyncing: true, lastError: null);
    try {
      while (_pending.isNotEmpty) {
        final item = _pending.removeFirst();
        state = state.copyWith(pendingCount: _pending.length);
        try {
          await runWithRetry(item.action);
        } catch (error) {
          _failed.add(item);
          state = state.copyWith(
            failedCount: _failed.length,
            lastError: '${item.label}: $error',
          );
        }
      }
    } finally {
      _running = false;
      state = state.copyWith(
        isSyncing: false,
        pendingCount: _pending.length,
        failedCount: _failed.length,
      );
    }
  }

  bool _isRetryable(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'failed-precondition' ||
          error.code == 'already-exists') {
        return false;
      }
      return error.code == 'unavailable' ||
          error.code == 'aborted' ||
          error.code == 'deadline-exceeded';
    }
    return true;
  }
}

final actionSyncControllerProvider =
    StateNotifierProvider<ActionSyncController, ActionSyncState>(
  (ref) => ActionSyncController(),
);


