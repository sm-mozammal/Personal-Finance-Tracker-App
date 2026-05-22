import '../constants/api_endpoints.dart';

class AppConfig {
  final String baseUrl;

  const AppConfig({required this.baseUrl});

  factory AppConfig.production() {
    return const AppConfig(baseUrl: ApiEndpoints.baseUrl);
  }
}
