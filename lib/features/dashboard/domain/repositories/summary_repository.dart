import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/summary.dart';

abstract class SummaryRepository {
  Future<Either<Failure, Summary>> getSummary();
}
