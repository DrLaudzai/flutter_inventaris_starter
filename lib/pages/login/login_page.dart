import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import '../dashboard/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final storage = const FlutterSecureStorage();
  bool loading = false;

  Future<void> _doLogin() async {
    if (emailCtrl.text.isEmpty || passCtrl.text.isEmpty) return;

    setState(() => loading = true);

    try {
      final res = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/login'),
        headers: {'Accept': 'application/json'},
        body: {
          'email': emailCtrl.text.trim(),
          'password': passCtrl.text,
        },
      );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final user = data['user'];
      final roleName = user['roles'][0]['name'];

      if (kIsWeb) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('userId', user['id'].toString()); // ✅ simpan ID user
        await prefs.setString('userName', user['name']);
        await prefs.setString('userRole', roleName);
        await prefs.setString('user_id', data['user']['id']); // ✅ tambahkan ini
      } else {
        await storage.write(key: 'token', value: data['token']);
        await storage.write(key: 'userId', value: user['id'].toString()); // ✅
        await storage.write(key: 'userName', value: user['name']);
        await storage.write(key: 'userRole', value: roleName);
        await storage.write(key: 'user_id', value: data['user']['id']); // ✅ tambahkan ini
      }

      if (!mounted) return;
      final args = ModalRoute.of(context)?.settings.arguments;
      String? redirect = (args is Map) ? args['redirect'] : null;

      if (redirect != null && redirect.isNotEmpty) {
        Navigator.pushReplacementNamed(context, redirect);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardPage()),
        );
      }

      print('Redirect after login: $redirect');
      print('User ID saved: ${user['id']}'); 

      } else {
        final msg = jsonDecode(res.body)['message'] ?? 'Login gagal';
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 99, 115, 255),
              Color.fromARGB(255, 158, 169, 219)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 12,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.inventory_2,
                        size: 80, color: Color(0xFF6C63FF)),
                    const SizedBox(height: 16),
                    const Text(
                      'Inventaris App',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF512DA8),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.email),
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock),
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color(0xFF6C63FF),
                        ),
                        onPressed: loading ? null : _doLogin,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2)
                            : const Text(
                                'LOGIN',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
