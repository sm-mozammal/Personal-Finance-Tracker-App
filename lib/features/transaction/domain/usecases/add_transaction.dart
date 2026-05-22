import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransaction extends UseCase<TransactionEntity, TransactionEntity> {
  final TransactionRepository repository;

  AddTransaction(this.repository);

  @override
  Future<Either<Failure, TransactionEntity>> call(TransactionEntity params) {
    return repository.addTransaction(params);
  }
}
