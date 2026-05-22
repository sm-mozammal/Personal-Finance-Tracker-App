import 'package:dio/dio.dart';

import 'exceptions.dart';
import 'failures.dart';

class ErrorMapper {
  Failure mapToFailure(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is ServerException) {
      return ServerFailure(error.message, code: error.statusCode);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    if (error is DioException) {
      return _fromDio(error);
    }
    return UnknownFailure('Something went wrong. Please try again.');
  }

  Failure _fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    String message = 'Unable to reach server. Please try again.';
    if (data is Map && data['message'] is String) {
      message = data['message'] as String;
    } else if (error.message != null) {
      message = error.message!;
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return NetworkFailure('Network timeout. Please retry.');
    }

    if (statusCode != null && statusCode >= 400) {
      return ServerFailure(message, code: statusCode);
    }

    return NetworkFailure(message);
  }
}
