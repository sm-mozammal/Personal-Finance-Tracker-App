import 'package:flutter_test/flutter_test.dart';

import 'package:spendarc/core/sync/sync_isolate.dart';
import 'package:spendarc/core/sync/sync_models.dart';

void main() {
  test('SyncIsolate returns pending writes', () async {
    final isolate = SyncIsolate();
    final writes = [
      QueuedWrite(
        id: '1',
        operation: SyncOperation.create,
        payload: const {'id': '1'},
        queuedAt: DateTime(2024, 1, 1),
      ),
    ];

    final result = await isolate.diffQueue(writes);

    expect(result.pendingWrites, writes);
  });
}
