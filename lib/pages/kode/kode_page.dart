import 'package:flutter/material.dart';
import '../../models/kode.dart';
import '../../services/api_service.dart';
import 'kode_form_page.dart';

class KodePage extends StatefulWidget {
  const KodePage({Key? key}) : super(key: key);

  @override
  _KodePageState createState() => _KodePageState();
}

class _KodePageState extends State<KodePage> {
  late Future<List<Kode>> kodes;

  @override
  void initState() {
    super.initState();
    _loadKodes();
  }

  void _loadKodes() {
    setState(() {
      kodes = ApiService.getKodes();
    });
  }

  Future<void> _deleteKode(String id) async {
    await ApiService.deleteKode(id);
    _loadKodes();
  }

  Future<void> _openForm({Kode? kode}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => KodeFormPage(kode: kode)),
    );
    if (result == true) _loadKodes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Kode")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Kode>>(
        future: kodes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada kode"));
          }

          final data = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final kode = data[i];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.qr_code, size: 36, color: Colors.blue),
                  ),
                  title: Text(
                    kode.kode,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Jumlah item: ${kode.jumlah}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => _openForm(kode: kode),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteKode(kode.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
