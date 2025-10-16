import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:inventaris_flutter/models/loan.dart';
import 'package:inventaris_flutter/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item.dart';
import '../models/kode.dart';
import '../models/role.dart';

class ApiService {
  static final String baseUrl = kIsWeb
      ? "http://127.0.0.1:8000/api"   // web
      : "http://10.0.2.2:8000/api";  // emulator android

  static const Duration _timeout = Duration(seconds: 15);
  static final _storage = const FlutterSecureStorage();

  static Object? get currentUserId => null;

  /// Ambil token dari secure storage
  static Future<String?> _getToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token');
    } else {
      return await _storage.read(key: 'token');
    }
  }

  /// Header dengan auth
  static Future<Map<String, String>> _headers({bool withJson = true}) async {
    final token = await _getToken();
    return {
      'Accept': 'application/json',
      if (withJson) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>?> get(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _headers();

    try {
      final response = await http.get(url, headers: headers).timeout(_timeout);

      print('📡 GET $url => ${response.statusCode}');
      print('🧾 Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        // bisa berupa {"data": {...}} atau langsung {...}
        return body is Map<String, dynamic> && body.containsKey('data')
            ? body['data']
            : body;
      } else {
        print('❌ Gagal ambil data: ${response.body}');
        return null;
      }
    } catch (e) {
      print('🚨 Error GET $endpoint: $e');
      return null;
    }
  }


  // ---------- LOGIN ----------
  static Future<Map<String, dynamic>> login(String email, String password, dynamic user) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('role', user.role); // "admin" atau "pegawai"

    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data;
    } else {
      throw Exception('Login gagal: ${res.statusCode} ${res.body}');
    }
  }

  static Future<void> logout() async {
    await http.post(Uri.parse('$baseUrl/logout'), headers: await _headers());
    await _storage.deleteAll();
  }

  // ---------- KODES ----------
  static Future<List<Kode>> getKodes() async {
    final res = await http.get(Uri.parse('$baseUrl/kodes'), headers: await _headers())
        .timeout(_timeout);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final List data = body is List ? body : body['data'];
      return data.map((e) => Kode.fromJson(e)).toList();
    }
    throw Exception('GET /kodes ${res.statusCode}: ${res.body}');
  }

  static Future<void> createKode(String kode) async {
    final res = await http.post(
      Uri.parse('$baseUrl/kodes'),
      headers: await _headers(),
      body: jsonEncode({'kode': kode}),
    );
    if (res.statusCode != 201) throw Exception('Gagal tambah kode');
  }

  static Future<void> updateKode(String id, String kode) async {
    final res = await http.put(
      Uri.parse('$baseUrl/kodes/$id'),
      headers: await _headers(),
      body: jsonEncode({'kode': kode}),
    );
    if (res.statusCode != 200) throw Exception('Gagal update kode');
  }

  static Future<void> deleteKode(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/kodes/$id'),
        headers: await _headers());
    if (res.statusCode != 200) throw Exception('Gagal hapus kode');
  }

  // ---------- ITEMS ----------
  static Future<List<Item>> getItems() async {
    final res = await http.get(Uri.parse("$baseUrl/items"), headers: await _headers());
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Item.fromJson(e)).toList();
    }
    throw Exception("Gagal ambil data items");
  }

  static Future<bool> createItem(Item item, {File? imageFile, Uint8List? imageBytes}) async {
    var request = http.MultipartRequest("POST", Uri.parse("$baseUrl/items"));
    request.headers.addAll(await _headers(withJson: false));
    request.fields.addAll({
      'kode_id': item.kodeId,
      'name': item.name,
      'kategori': item.kategori,
      'kondisi': item.kondisi,
      'harga': item.harga.toString(),
      'lokasi': item.lokasi,
      'notes': item.notes ?? '',
    });

    // ✅ Upload gambar
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', imageFile.path),
      );
    } else if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes('gambar', imageBytes, filename: 'upload.jpg'),
      );
    }

    final res = await request.send();
    return res.statusCode == 201;
  }

  static Future<bool> updateItem(Item item, {File? imageFile, Uint8List? imageBytes}) async {
    var request = http.MultipartRequest("POST", Uri.parse("$baseUrl/items/${item.id}"));
    request.headers.addAll(await _headers(withJson: false));
    request.fields['_method'] = 'PUT';
    request.fields.addAll({
      'kode_id': item.kodeId,
      'name': item.name,
      'kategori': item.kategori,
      'kondisi': item.kondisi,
      'harga': item.harga.toString(),
      'lokasi': item.lokasi,
      'notes': item.notes ?? '',
    });

    // ✅ Upload gambar
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', imageFile.path),
      );
    } else if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes('gambar', imageBytes, filename: 'upload.jpg'),
      );
    }

    final res = await request.send();
    return res.statusCode == 200;
  }

  static Future<void> deleteItem(String id) async {
    final res = await http.delete(Uri.parse("$baseUrl/items/$id"),
        headers: await _headers());
    if (res.statusCode != 200) throw Exception("Gagal hapus item");
  }

  // ---------- LOANS ----------
  static Future<List<Loan>> getLoans() async {
    final res = await http.get(Uri.parse('$baseUrl/loans'), headers: await _headers());
    
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Loan.fromJson(e)).toList();
    }
    throw Exception('Gagal ambil loan: ${res.statusCode} ${res.body}');
  }

    /// ✅ Ambil semua loan tanpa filter status (untuk halaman detail item)
  static Future<List<Loan>> getAllLoans() async {
    final res = await http.get(Uri.parse('$baseUrl/loans/all'), headers: await _headers());

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Loan.fromJson(e)).toList();
    }
    throw Exception('Gagal ambil semua loan: ${res.statusCode} ${res.body}');
  }


  static Future<List<Item>> getAvailableItems() async {
    final res = await http.get(Uri.parse('$baseUrl/items?status=available'),
        headers: await _headers());
    if (res.statusCode != 200) throw Exception("Gagal ambil data items");
    final data = jsonDecode(res.body) as List;
    return data.map((e) => Item.fromJson(e)).toList();
  }

  static Future<Loan> createLoan({
    required String itemId,
    required DateTime loanDate,
    required String alasan,
  }) async {
    final body = jsonEncode({
      'item_id': itemId,
      'loan_date': loanDate.toIso8601String(),
      'alasan': alasan,
    });
    final res = await http.post(Uri.parse('$baseUrl/loans'),
        headers: await _headers(), body: body);
    if (res.statusCode == 201) {
      return Loan.fromJson(jsonDecode(res.body)['data']);
    }
    throw Exception('Gagal buat loan: ${res.statusCode} ${res.body}');
  }

  /// ✅ Approve dengan upload gambar
  static Future<void> approveLoan(String id, {String? reason, File? imageFile, Uint8List? imageBytes}) async {
    var request = http.MultipartRequest("POST", Uri.parse('$baseUrl/loans/$id/approve'));
    request.headers.addAll(await _headers(withJson: false));
    if (reason != null && reason.isNotEmpty) {
      request.fields['reason'] = reason;
    }

        // ✅ Upload gambar
    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', imageFile.path),
      );
    } else if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes('gambar', imageBytes, filename: 'upload.jpg'),
      );
    }

    final res = await request.send();
    if (res.statusCode != 200) {
      throw Exception('Gagal approve loan: ${res.statusCode}');
    }
  }

  static Future<void> rejectLoan(String id, String reason,{required String alasanAdmin}) async {
    final headers = await _headers();
    headers['Content-Type'] = 'application/json'; // ✅ pastikan JSON

    final res = await http.post(
      Uri.parse('$baseUrl/loans/$id/reject'),
      headers: headers,
      body: jsonEncode({'alasan_admin': alasanAdmin}),
    );

    if (res.statusCode != 200) {
      throw Exception('Gagal reject: ${res.statusCode} ${res.body}');
    }
  }

  /// ✅ Return dengan kondisi + tanggal
  static Future<void> returnedLoan(String id, {required String kondisi, required String returnDate}) async {
    final res = await http.post(
      Uri.parse('$baseUrl/loans/$id/returned'),
      headers: await _headers(),
      body: jsonEncode({
        'kondisi': kondisi,
        'return_date': returnDate,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal return: ${res.statusCode} ${res.body}');
    }
  }

  static Future<void> updateStatus(String id, String status) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/loans/$id'),
      headers: await _headers(),
      body: jsonEncode({'status': status}),
    );
    if (res.statusCode != 200) throw Exception('Gagal update status: ${res.body}');
  }

  static Future<List<Loan>> getHistory() async {
    final res = await http.get(
      Uri.parse('$baseUrl/loans/history'), // 🔑 ubah di sini
      headers: await _headers(),
    );
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Loan.fromJson(e)).toList();
    }
    throw Exception('Failed to load history');
  }

 // ---------- ROLES ----------
  static Future<List<Role>> getRoles() async {
    final url = Uri.parse('$baseUrl/roles');
    final response = await http.get(url, headers: await _headers());

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final List data = body is List ? body : body['data'] ?? [];
      return data.map((e) => Role.fromJson(e)).toList();
    } else {
      throw Exception(
          'Gagal memuat roles: ${response.statusCode} ${response.body}');
    }
  }

  static Future<void> createRole(String name) async {
    final res = await http.post(
      Uri.parse('$baseUrl/roles'),
      headers: await _headers(),
      body: jsonEncode({'name': name}),
    );

    print('CREATE ROLE RESPONSE: ${res.statusCode} -> ${res.body}'); // Tambahkan ini

    if (res.statusCode != 201) {
      throw Exception('Gagal menambah role: ${res.statusCode} ${res.body}');
    }
  }


  static Future<void> updateRole(String id, String name) async {
    final res = await http.put(
      Uri.parse('$baseUrl/roles/$id'),
      headers: await _headers(),
      body: jsonEncode({
        'name': name.trim(), // ✅ update cuma name juga
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Gagal update role: ${res.statusCode} ${res.body}');
    }
  }

  static Future<void> deleteRole(String id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/roles/$id'),
      headers: await _headers(),
    );

    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Gagal hapus role: ${res.statusCode} ${res.body}');
    }
  }


  // ---------- USERS ----------
  static Future<List<User>> getUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/users'), headers: await _headers());
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => User.fromJson(e)).toList();
    }
    throw Exception('Gagal ambil data users');
  }

  static Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required List<String> roles,
  }) async {
    final body = {
      "name": name,
      "email": email,
      "password": password,
      "password_confirmation": password,
      "roles": roles,
    };
    final res = await http.post(Uri.parse('$baseUrl/users'),
        headers: await _headers(), body: jsonEncode(body));
    if (res.statusCode != 201) {
      throw Exception('Gagal tambah user: ${res.body}');
    }
  }

  static Future<void> updateUser({
    required String id,
    required String name,
    required String email,
    String? password,
    List<String>? roles, required res,
  }) async {
    final Map<String, dynamic> body = {
      "_method": "PUT",
      "name": name,
      "email": email,
    };
    if (password != null && password.isNotEmpty) {
      body["password"] = password;
      body["password_confirmation"] = password;
    }
    if (roles != null && roles.isNotEmpty) {
      body["roles"] = roles;
    }
    final res = await http.post(Uri.parse('$baseUrl/users/$id'),
        headers: await _headers(), body: jsonEncode(body));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Gagal update user: ${res.body}');
    }
  }

  static Future<void> deleteUser(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/users/$id'),
        headers: await _headers());
    if (res.statusCode != 204 && res.statusCode != 200) {
      throw Exception('Gagal hapus user: ${res.body}');
    }
  }

  static Future<List<String>> getRoleNames() async {
    final roles = await getRoles();
    return roles.map((r) => r.name).toList();
  }

  static Future<void> saveItem(Item item, {File? file, Uint8List? bytes}) async {}

  static Future getCurrentUser() async {}

}
