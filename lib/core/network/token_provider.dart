abstract class TokenProvider {
  Future<String?> getToken();
}

class InMemoryTokenProvider implements TokenProvider {
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  @override
  Future<String?> getToken() async => _token;
}
