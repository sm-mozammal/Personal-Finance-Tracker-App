import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/category_breakdown.dart';
import '../repositories/analytics_repository.dart';

class GetCategoryBreakdown extends UseCase<List<CategoryBreakdown>, NoParams> {
  final AnalyticsRepository repository;

  GetCategoryBreakdown(this.repository);

  @override
  Future<Either<Failure, List<CategoryBreakdown>>> call(NoParams params) {
    return repository.getCategoryBreakdown();
  }
}
