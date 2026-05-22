import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:spendarc/core/error/error_mapper.dart';
import 'package:spendarc/core/streams/app_event_bus.dart';
import 'package:spendarc/core/sync/sync_queue.dart';
import 'package:spendarc/features/transaction/data/datasources/transaction_local_data_source.dart';
import 'package:spendarc/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:spendarc/features/transaction/domain/entities/transaction.dart';

class MockLocalDataSource extends Mock implements TransactionLocalDataSource {}

class MockSyncQueue extends Mock implements SyncQueue {}

void main() {
  test('Repository queues write when offline', () async {
    final local = MockLocalDataSource();
    final syncQueue = MockSyncQueue();

    when(() => local.addTransaction(any())).thenAnswer((_) async {});
    when(() => syncQueue.enqueue(any())).thenAnswer((_) async {});

    final repository = TransactionRepositoryImpl(
      localDataSource: local,
      syncQueue: syncQueue,
      errorMapper: ErrorMapper(),
      eventBus: AppEventBus(),
    );

    final transaction = TransactionEntity(
      id: '1',
      title: 'Dinner',
      amount: 20,
      category: 'Food',
      type: TransactionType.expense,
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
      isSynced: false,
    );

    final result = await repository.addTransaction(transaction);

    expect(result, isA<Right>());
    verify(() => syncQueue.enqueue(any())).called(1);
  });
}
