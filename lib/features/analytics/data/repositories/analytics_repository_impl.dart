import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/category_breakdown.dart';
import '../../domain/entities/trend.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_local_data_source.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AnalyticsLocalDataSource localDataSource;
  final ErrorMapper errorMapper;

  AnalyticsRepositoryImpl({
    required this.localDataSource,
    required this.errorMapper,
  });

  @override
  Future<Either<Failure, List<TrendPoint>>> getTrend() async {
    try {
      final trend = await localDataSource.getTrend();
      return Right(trend);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }

  @override
  Future<Either<Failure, List<CategoryBreakdown>>>
  getCategoryBreakdown() async {
    try {
      final breakdown = await localDataSource.getCategoryBreakdown();
      return Right(breakdown);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }
}
