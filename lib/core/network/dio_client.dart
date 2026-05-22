import 'package:dio/dio.dart';

import '../constants/api_endpoints.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logger_interceptor.dart';
import 'token_provider.dart';

class DioClient {
  final Dio _dio;

  DioClient(this._dio, {required TokenProvider tokenProvider}) {
    _dio.options
      ..baseUrl = ApiEndpoints.baseUrl
      ..connectTimeout = ApiEndpoints.connectTimeout
      ..receiveTimeout = ApiEndpoints.receiveTimeout
      ..headers = {'Content-Type': 'application/json'};

    _dio.interceptors.addAll([
      AuthInterceptor(tokenProvider),
      ErrorInterceptor(),
      LoggerInterceptor(),
    ]);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _dio.get<T>(path, queryParameters: queryParameters);
  }

  Future<Response<T>> post<T>(String path, {dynamic data}) {
    return _dio.post<T>(path, data: data);
  }

  Future<Response<T>> delete<T>(String path, {dynamic data}) {
    return _dio.delete<T>(path, data: data);
  }
}
