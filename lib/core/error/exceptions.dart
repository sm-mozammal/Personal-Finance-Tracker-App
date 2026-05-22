class ServerException implements Exception {
  final int? statusCode;
  final String message;

  const ServerException({this.statusCode, required this.message});
}

class CacheException implements Exception {
  final String message;

  const CacheException(this.message);
}

class NetworkException implements Exception {
  final String message;

  const NetworkException(this.message);
}
