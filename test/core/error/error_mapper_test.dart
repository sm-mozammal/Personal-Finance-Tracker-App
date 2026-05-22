import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendarc/core/error/error_mapper.dart';
import 'package:spendarc/core/error/failures.dart';

void main() {
  test('ErrorMapper returns ServerFailure for dio responses', () {
    final mapper = ErrorMapper();
    final response = Response(
      requestOptions: RequestOptions(path: '/'),
      statusCode: 500,
      data: {'message': 'Server down'},
    );
    final error = DioException(
      requestOptions: RequestOptions(path: '/'),
      response: response,
      type: DioExceptionType.badResponse,
    );

    final failure = mapper.mapToFailure(error);

    expect(failure, isA<ServerFailure>());
    expect(failure.userMessage, 'Server down');
  });
}
