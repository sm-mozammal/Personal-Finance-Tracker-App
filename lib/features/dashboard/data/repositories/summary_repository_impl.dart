import 'package:dartz/dartz.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/summary.dart';
import '../../domain/repositories/summary_repository.dart';
import '../datasources/summary_local_data_source.dart';

class SummaryRepositoryImpl implements SummaryRepository {
  final SummaryLocalDataSource localDataSource;
  final ErrorMapper errorMapper;

  SummaryRepositoryImpl({
    required this.localDataSource,
    required this.errorMapper,
  });

  @override
  Future<Either<Failure, Summary>> getSummary() async {
    try {
      final summary = await localDataSource.getSummary();
      return Right(summary);
    } catch (error) {
      return Left(errorMapper.mapToFailure(error));
    }
  }
}
