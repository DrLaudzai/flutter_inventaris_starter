import 'package:flutter/material.dart';
import 'package:inventaris_flutter/pages/loan/loan_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/item/item_page.dart';
import '../pages/kode/kode_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              'Inventaris App',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const DashboardPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory),
            title: const Text('Items'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ItemPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code),
            title: const Text("Kode"),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const KodePage())
              ); // 🔹 buka KodePage
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_box),
            title: const Text("Loan"),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoanPage())
              ); // 🔹 buka KodePage
            },
          ),
          // Tambah menu lain di sini
        ],
      ),
    );
  }
}
