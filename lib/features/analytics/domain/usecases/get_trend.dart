import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/trend.dart';
import '../repositories/analytics_repository.dart';

class GetTrend extends UseCase<List<TrendPoint>, NoParams> {
  final AnalyticsRepository repository;

  GetTrend(this.repository);

  @override
  Future<Either<Failure, List<TrendPoint>>> call(NoParams params) {
    return repository.getTrend();
  }
}
