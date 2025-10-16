import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _storage = FlutterSecureStorage();
  static String? token;

  static var userName;

  static Future<void> saveToken(String tokenValue) async {
    token = tokenValue;
    await _storage.write(key: 'token', value: tokenValue);
  }

  static Future<void> loadToken() async {
    token = await _storage.read(key: 'token');
  }

  static Future<void> clearToken() async {
    token = null;
    await _storage.delete(key: 'token');
  }

  static Future<void> clear() async {}

  static Future<void> saveAuth({required String token, required int userId, required String name}) async {}

  static Future getToken() async {}
}
