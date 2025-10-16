import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';

class ApiClient {
  // Emulator Android pakai 10.0.2.2, real device pakai IP laptop
  static String baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static Map<String, String> _headers({bool withAuth = true}) {
    final headers = {'Content-Type': 'application/json'};
    if (withAuth && AuthStorage.token != null) {
      headers['Authorization'] = 'Bearer ${AuthStorage.token}';
    }
    return headers;
  }

  static Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: query);
  }

  static Future<http.Response> get(String path,
      {Map<String, dynamic>? query, bool auth = true}) {
    return http.get(_uri(path, query), headers: _headers(withAuth: auth));
  }

  static Future<http.Response> post(String path,
      {Object? body, bool auth = true}) {
    return http.post(
      _uri(path),
      headers: _headers(withAuth: auth),
      body: body is String ? body : jsonEncode(body),
    );
  }

  static Future<http.Response> put(String path,
      {Object? body, bool auth = true}) {
    return http.put(
      _uri(path),
      headers: _headers(withAuth: auth),
      body: body is String ? body : jsonEncode(body),
    );
  }

  static Future<http.Response> delete(String path,
      {Object? body, bool auth = true}) {
    return http.delete(
      _uri(path),
      headers: _headers(withAuth: auth),
      body: body is String ? body : jsonEncode(body),
    );
  }
}
