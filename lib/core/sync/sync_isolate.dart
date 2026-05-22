import 'dart:isolate';

import 'sync_models.dart';

class SyncIsolate {
  Future<SyncDiffResult> diffQueue(List<QueuedWrite> writes) {
    return Isolate.run(() {
      return SyncDiffResult(pendingWrites: writes);
    });
  }
}
