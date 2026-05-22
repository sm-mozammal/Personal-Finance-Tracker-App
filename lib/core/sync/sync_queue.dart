import 'package:hive/hive.dart';

import 'sync_models.dart';

class SyncQueue {
  final Box<Map> box;

  SyncQueue({required this.box});

  Future<void> enqueue(QueuedWrite write) async {
    await box.put(write.id, write.toJson());
  }

  Future<void> update(QueuedWrite write) async {
    await box.put(write.id, write.toJson());
  }

  List<QueuedWrite> getAll() {
    return box.values
        .map((value) => QueuedWrite.fromJson(Map<String, dynamic>.from(value)))
        .toList();
  }

  Future<void> remove(String id) async {
    await box.delete(id);
  }

  Future<void> clear() async {
    await box.clear();
  }
}
