import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/category_breakdown.dart';
import '../entities/trend.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, List<TrendPoint>>> getTrend();
  Future<Either<Failure, List<CategoryBreakdown>>> getCategoryBreakdown();
}
