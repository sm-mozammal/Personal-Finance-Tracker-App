import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:spendarc/features/transaction/domain/entities/transaction.dart';
import 'package:spendarc/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:spendarc/features/transaction/domain/usecases/add_transaction.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  test('AddTransaction delegates to repository', () async {
    final repository = MockTransactionRepository();
    final usecase = AddTransaction(repository);
    final transaction = TransactionEntity(
      id: '1',
      title: 'Lunch',
      amount: 12,
      category: 'Food',
      type: TransactionType.expense,
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
      isSynced: false,
    );

    when(
      () => repository.addTransaction(transaction),
    ).thenAnswer((_) async => Right(transaction));

    final result = await usecase(transaction);

    expect(result.isRight(), true);
    verify(() => repository.addTransaction(transaction)).called(1);
  });
}
