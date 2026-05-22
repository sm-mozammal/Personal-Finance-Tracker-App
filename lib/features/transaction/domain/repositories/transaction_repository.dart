import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  Future<Either<Failure, List<TransactionEntity>>> getTransactions();
  Future<Either<Failure, TransactionEntity>> addTransaction(
    TransactionEntity transaction,
  );
  Future<Either<Failure, String>> deleteTransaction(String id);
}
