import 'dart:async';

import '../platform/network_info.dart';
import '../streams/app_event_bus.dart';
import '../error/error_mapper.dart';
import '../error/failures.dart';
import '../error/exceptions.dart';
import 'sync_isolate.dart';
import 'sync_models.dart';
import 'sync_queue.dart';

abstract class SyncEndpoint {
  Future<void> apply(QueuedWrite write);
}

class SyncEngine {
  final SyncQueue queue;
  final SyncIsolate isolate;
  final NetworkInfo networkInfo;
  final SyncEndpoint endpoint;
  final ErrorMapper errorMapper;
  final AppEventBus eventBus;
  Timer? _timer;

  SyncEngine({
    required this.queue,
    required this.isolate,
    required this.networkInfo,
    required this.endpoint,
    required this.errorMapper,
    required this.eventBus,
  });

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 20), (_) async {
      await syncOnce();
    });
  }

  Future<void> syncOnce() async {
    if (!await networkInfo.isConnected) {
      return;
    }

    final writes = queue.getAll();
    if (writes.isEmpty) {
      return;
    }

    try {
      final diff = await isolate.diffQueue(writes);
      for (final write in diff.pendingWrites) {
        await endpoint.apply(write);
        await queue.remove(write.id);
      }
      eventBus.emit(const TransactionsChanged());
    } on ServerException catch (error) {
      final failure = errorMapper.mapToFailure(error);
      _handleFailure(failure);
    } catch (error) {
      _handleFailure(errorMapper.mapToFailure(error));
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _handleFailure(Failure failure) {
    if (failure is NetworkFailure) {
      return;
    }
  }
}
