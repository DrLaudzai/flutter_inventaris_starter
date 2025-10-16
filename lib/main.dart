import 'package:flutter/material.dart';
import 'package:inventaris_flutter/pages/history/history_page.dart';
import 'package:inventaris_flutter/pages/item/item_detail_page.dart';
import 'package:inventaris_flutter/pages/login/login_page.dart';
import 'package:inventaris_flutter/pages/dashboard/dashboard_page.dart';
import 'package:inventaris_flutter/pages/item/item_page.dart';
import 'package:inventaris_flutter/pages/loan/loan_page.dart';
import 'package:inventaris_flutter/pages/role/role_page.dart';
import 'package:inventaris_flutter/pages/user/user_page.dart';
import 'package:inventaris_flutter/pages/kode/kode_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventaris App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LoginPage(),

      // 🧭 Tambahkan semua route statis
      routes: {
        '/dashboard': (_) => const DashboardPage(),
        '/kodes': (_) => const KodePage(),
        '/items': (_) => const ItemPage(),
        '/loans': (_) => const LoanPage(),
        '/roles': (_) => const RolePage(),
        '/users': (_) => const UserPage(),
        '/history': (_) => const HistoryPage(),
        '/login': (_) => const LoginPage(),
      },

      // ⚙️ Ini penting → untuk menangani path dinamis seperti /item-detail/<id>
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';

        if (name.startsWith('/item-detail/')) {
          final id = name.replaceFirst('/item-detail/', '');
          return MaterialPageRoute(
            builder: (_) => ItemDetailPage(itemId: id),
            settings: settings,
          );
        }

        return null; // biar fallback ke route biasa
      },
    );
  }
}
