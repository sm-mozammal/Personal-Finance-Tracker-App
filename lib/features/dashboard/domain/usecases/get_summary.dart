import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/summary.dart';
import '../repositories/summary_repository.dart';

class GetSummary extends UseCase<Summary, NoParams> {
  final SummaryRepository repository;

  GetSummary(this.repository);

  @override
  Future<Either<Failure, Summary>> call(NoParams params) {
    return repository.getSummary();
  }
}
