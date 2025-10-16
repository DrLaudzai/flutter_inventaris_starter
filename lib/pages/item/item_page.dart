import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../models/item.dart';
import '../../services/api_service.dart';
import 'item_form_page.dart';

class ItemPage extends StatefulWidget {
  const ItemPage({Key? key}) : super(key: key);

  @override
  _ItemPageState createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  late Future<List<Item>> items;
  String role = '';
  late final String baseUrl;

  @override
  void initState() {
    super.initState();

    // 🔹 Atur base URL otomatis (ganti IP sesuai IP PC kamu)
    if (kIsWeb) {
      baseUrl = 'http://127.0.0.1:8000'; // IP LAN untuk Flutter Web
    } else if (Platform.isAndroid) {
      baseUrl = 'http://10.0.2.2:8000'; // Android emulator
    } else if (Platform.isIOS) {
      baseUrl = 'http://127.0.0.1:8000';
    } else {
      baseUrl = 'http://127.0.0.1:8000';
    }

    _loadItems();
  }

  void _loadItems() {
    setState(() {
      items = ApiService.getItems();
    });
  }

  Future<void> _deleteItem(String id) async {
    await ApiService.deleteItem(id);
    _loadItems();
  }

  Future<void> _openForm({Item? item}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ItemFormPage(item: item)),
    );
    if (result == true) _loadItems();
  }

  Widget _buildKondisiChip(String kondisi) {
    Color bgColor;
    switch (kondisi.toLowerCase()) {
      case "normal":
        bgColor = Colors.green;
        break;
      case "layak":
        bgColor = Colors.blue;
        break;
      case "tidak layak":
        bgColor = Colors.orange;
        break;
      case "rusak":
        bgColor = Colors.red;
        break;
      default:
        bgColor = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bgColor, width: 1.5),
      ),
      child: Text(
        kondisi,
        style: TextStyle(color: bgColor, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _buildImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path; // sudah URL penuh

    // Pastikan tidak double 'storage/storage'
    final cleanPath = path.replaceFirst(RegExp(r'^/?storage/'), 'storage/');

    return '$baseUrl/$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    role = (args?['role'] ?? '').toString().toLowerCase();
    final isAdmin = role == 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text("Items")),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _openForm(),
              child: const Icon(Icons.add),
            )
          : null,
      body: FutureBuilder<List<Item>>(
        future: items,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada data"));
          }

          final data = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final item = data[i];
              final imgUrl = item.gambarUrl != null && item.gambarUrl!.startsWith('http')
              ? item.gambarUrl!
              : '$baseUrl/storage/items/${item.gambar ?? ''}';
              final qrUrl = item.qrUrl ?? '';

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🖼️ Gambar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: imgUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                _buildImageUrl(item.gambarUrl ?? item.gambar ?? ''),
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(child: CircularProgressIndicator());
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint('❌ Gagal load gambar: $error');
                                  debugPrint('URL gagal: $imgUrl');
                                  return const Icon(Icons.broken_image, size: 40, color: Colors.grey);
                                },
                              ),
                            )
                          : const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
                      ),  
                      const SizedBox(width: 16),

                      // 📋 Detail item
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text("Kode: ${item.kodeBarang}"),
                            Text("Kategori: ${item.kategori}"),
                            Text("Harga: Rp${item.harga}"),
                            Text("Lokasi: ${item.lokasi}"),
                            if (item.notes != null && item.notes!.isNotEmpty)
                              Text("Catatan: ${item.notes}"),
                            const SizedBox(height: 8),
                            _buildKondisiChip(item.kondisi),
                          ],
                        ),
                      ),
                     // ⚙️ Aksi tombol (Admin & Pegawai)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🔹 Tombol QR — semua role bisa lihat
                          IconButton(
                            icon: const Icon(Icons.qr_code, color: Colors.green),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  title: Text("QR ${item.name}"),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (qrUrl.isNotEmpty)
                                        Image.network(
                                          qrUrl.startsWith('http')
                                              ? qrUrl
                                              : '$baseUrl/storage/${item.qrPath}',
                                          height: 200,
                                          errorBuilder: (c, e, s) => const Text("QR gagal dimuat"),
                                        )
                                      else
                                        const Text("QR belum tersedia"),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Tutup"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          // 🔹 Tombol Edit & Delete — hanya untuk admin
                          if (isAdmin) ...[
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _openForm(item: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteItem(item.id),
                            ),
                          ],
                        ],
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
