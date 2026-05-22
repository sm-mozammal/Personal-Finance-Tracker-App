import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_service.dart';
import '../datasources/transaction_local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionSyncEndpoint implements SyncEndpoint {
  final TransactionLocalDataSource localDataSource;

  TransactionSyncEndpoint(this.localDataSource);

  @override
  Future<void> apply(QueuedWrite write) async {
    switch (write.operation) {
      case SyncOperation.create:
      case SyncOperation.update:
        final existing = await localDataSource.getTransaction(write.id);
        if (existing == null) {
          return;
        }
        final updated = TransactionModel.fromEntity(
          existing.copyWith(isSynced: true),
        );
        await localDataSource.updateTransaction(updated);
        return;
      case SyncOperation.delete:
        return;
    }
  }
}
