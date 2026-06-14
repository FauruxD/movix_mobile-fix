import 'package:web/web.dart' as web;

class SecureStorageService {
  const SecureStorageService();

  static const tokenKey = 'movix_api_token';

  Future<String?> readToken() async =>
      web.window.localStorage.getItem(tokenKey);

  Future<void> saveToken(String token) async {
    web.window.localStorage.setItem(tokenKey, token);
  }

  Future<void> clearToken() async {
    web.window.localStorage.removeItem(tokenKey);
  }
}
