import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/streams/app_event_bus.dart';
import '../../../../core/sync/sync_models.dart';
import '../../../../core/sync/sync_queue.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;
  final SyncQueue syncQueue;
  final ErrorMapper errorMapper;
  final AppEventBus eventBus;

  TransactionRepositoryImpl({
    required this.localDataSource,
    required this.syncQueue,
    required this.errorMapper,
    required this.eventBus,
  });

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions() async {
    try {
      final local = await localDataSource.getTransactions();
      return Right(local);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }

  @override
  Future<Either<Failure, TransactionEntity>> addTransaction(
    TransactionEntity transaction,
  ) async {
    try {
      final updated = transaction.copyWith(
        isSynced: false,
        updatedAt: DateTime.now(),
      );
      final model = TransactionModel.fromEntity(updated);
      await localDataSource.addTransaction(model);
      await syncQueue.enqueue(
        QueuedWrite(
          id: transaction.id,
          operation: SyncOperation.create,
          payload: model.toJson(),
          queuedAt: DateTime.now(),
        ),
      );
      eventBus.emit(const TransactionsChanged());
      return Right(updated);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }

  @override
  Future<Either<Failure, String>> deleteTransaction(String id) async {
    try {
      await localDataSource.deleteTransaction(id);
      await syncQueue.enqueue(
        QueuedWrite(
          id: id,
          operation: SyncOperation.delete,
          payload: {'id': id},
          queuedAt: DateTime.now(),
        ),
      );
      eventBus.emit(const TransactionsChanged());
      return Right(id);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }
}
