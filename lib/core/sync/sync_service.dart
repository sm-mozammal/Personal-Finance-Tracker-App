import 'dart:math';

import '../error/error_mapper.dart';
import '../platform/network_info.dart';
import '../streams/app_event_bus.dart';
import 'sync_isolate.dart';
import 'sync_models.dart';
import 'sync_queue.dart';

class SyncReport {
  final int syncedCount;

  const SyncReport({required this.syncedCount});
}

abstract class SyncEndpoint {
  Future<void> apply(QueuedWrite write);
}

class SyncService {
  final SyncQueue queue;
  final SyncIsolate isolate;
  final NetworkInfo networkInfo;
  final ErrorMapper errorMapper;
  final AppEventBus eventBus;
  final SyncEndpoint endpoint;
  final Random _random = Random();

  SyncService({
    required this.queue,
    required this.isolate,
    required this.networkInfo,
    required this.errorMapper,
    required this.eventBus,
    required this.endpoint,
  });

  Future<SyncReport> syncPending() async {
    if (!await networkInfo.isConnected) {
      return const SyncReport(syncedCount: 0);
    }

    final writes = queue.getAll();
    if (writes.isEmpty) {
      return const SyncReport(syncedCount: 0);
    }

    await Future.delayed(_simulateLatency());

    try {
      final diff = await isolate.diffQueue(writes);
      var syncedCount = 0;

      for (final write in diff.pendingWrites) {
        final applied = await _applyWrite(write);
        if (applied) {
          await queue.remove(write.id);
          syncedCount += 1;
        }
      }

      if (syncedCount > 0) {
        eventBus.emit(const TransactionsChanged());
      }

      return SyncReport(syncedCount: syncedCount);
    } catch (error) {
      throw errorMapper.mapToFailure(error);
    }
  }

  Duration _simulateLatency() {
    return Duration(milliseconds: 1000 + _random.nextInt(1000));
  }

  Future<bool> _applyWrite(QueuedWrite write) async {
    try {
      await endpoint.apply(write);
      return true;
    } catch (error) {
      final updatedWrite = QueuedWrite(
        id: write.id,
        operation: write.operation,
        payload: write.payload,
        queuedAt: write.queuedAt,
        attempts: write.attempts + 1,
        lastTriedAt: DateTime.now(),
      );
      await queue.update(updatedWrite);
      throw errorMapper.mapToFailure(error);
    }
  }
}
