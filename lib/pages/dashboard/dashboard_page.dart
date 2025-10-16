// ignore_for_file: unused_local_variable

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:inventaris_flutter/pages/login/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int totalItems = 0;
  int totalKodes = 0;
  int totalDipinjam = 0;
  int totalRusak = 0;
  bool isLoading = true;

  final storage = const FlutterSecureStorage();
  String userName = '';
  String userRole = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadUser();
  }

  Future<void> _loadUser() async {
    if (kIsWeb) {
      // Baca dari SharedPreferences kalau di Web
      final prefs = await SharedPreferences.getInstance();
      userName = prefs.getString('userName') ?? '';
      userRole = prefs.getString('userRole') ?? '';
    } else {
      // Baca dari FlutterSecureStorage kalau di Mobile
      userName = await storage.read(key: 'userName') ?? '';
      userRole = await storage.read(key: 'userRole') ?? '';
    }

    print('User loaded: $userName ($userRole)');
    setState(() {});
  }

  Future<void> _logout() async {
    final token = await storage.read(key: 'token');
    if (token != null) {
      await http.post(
        Uri.parse('http://127.0.0.1:8000/api/logout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
    }

    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } else {
      await storage.deleteAll();
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }


  Future<void> _loadStats() async {
  try {
    // ambil semua data yang dibutuhkan
    final items = await ApiService.getItems();
    final kodes = await ApiService.getKodes();
    final loans = await ApiService.getLoans();   // <=== tambah ini

    setState(() {
      totalItems = items.length;
      totalKodes = kodes.length;

      // hitung barang yang SEDANG dipinjam:
      // status 'approved' (atau 'borrowed' sesuai API) dan belum dikembalikan
      totalDipinjam = loans
          .where((l) =>
              l.status.toLowerCase() == 'approved' &&
              (l.returnedAt == null || l.returnedAt!.isEmpty))
          .length;

      // hitung item rusak
      totalRusak = items
          .where((i) => i.kondisi.toLowerCase() == "rusak")
          .length;

      isLoading = false;
    });
  } catch (e) {
    debugPrint("Error load stats: $e");
  }
}


  // === Tambahan helper cek role ===
  bool get isAdmin => userRole.toLowerCase() == 'admin';
  bool get isPegawai => userRole.toLowerCase() == 'pegawai';

  Widget buildStatCard(String title, int value, IconData icon, Color color) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.7), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              "$value",
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('Dashboard'),
        actions: [
          if (userName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Text(
                  '$userName ($userRole)',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),

      // ===== Drawer =====
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF6C2BD9)),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "Menu",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () => Navigator.pop(context),
            ),

            ExpansionTile(
              leading: const Icon(Icons.folder),
              title: const Text("Manage Content"),
              children: [

            // ===== Item menu selalu tampil =====
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text("Items"),
              onTap: () => Navigator.pushNamed(
                context,
                "/items",
                arguments: {"role": userRole},
              ),
            ),

            // ===== Loan, hanya pegawai yang boleh tambah =====
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text("Loan"),
              onTap: () => Navigator.pushNamed(
                context,
                "/loans",
                arguments: {"role": userRole},
              ),
            ),

            // ===== History (jika ada) =====
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text("History"),
              onTap: () => Navigator.pushNamed(context, "/history"),
            ),
          ],
        ),

            // ===== Master hanya untuk admin =====
            if (userRole.toLowerCase() == 'admin')
              ExpansionTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text("Master"),
                children: [
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text("Roles"),
                    onTap: () => Navigator.pushNamed(context, "/roles"),
                  ),
                  ListTile(
                    leading: const Icon(Icons.people),
                    title: const Text("Users"),
                    onTap: () => Navigator.pushNamed(context, "/users"),
                  ),
                  ListTile(
                    leading: const Icon(Icons.qr_code),
                    title: const Text("ID Items"),
                    onTap: () => Navigator.pushNamed(context, "/kodes"),
                  ),
                ],
              ),
          ],
        ),
      ),

  body: isLoading
      ? const Center(child: CircularProgressIndicator())
      : GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            buildStatCard(
                "Total Items", totalItems, Icons.inventory_2, Colors.blue),
            buildStatCard(
                "ID Items", totalKodes, Icons.qr_code, Colors.purple),
            buildStatCard(
                "Dipinjam", totalDipinjam, Icons.assignment_return, Colors.orange),
            buildStatCard(
                "Rusak", totalRusak, Icons.warning, Colors.red),
          ],
        ),
      );
    }
  }
