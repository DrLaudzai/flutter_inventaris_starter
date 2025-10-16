import 'package:flutter/material.dart';
import 'package:inventaris_flutter/models/loan.dart';
import 'package:inventaris_flutter/services/api_service.dart';

class ItemDetailPage extends StatefulWidget {
  final String? itemId;

  const ItemDetailPage({Key? key, this.itemId}) : super(key: key);

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  Map<String, dynamic>? item;
  List<Loan> loans = [];
  bool loading = true;
  late String itemId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    itemId = widget.itemId ?? (args is Map ? args['id']?.toString() ?? '' : '');

    if (itemId.isEmpty) {
      final uri = Uri.base;
      final segments = uri.fragment.split('/');
      if (segments.length >= 3 && segments[1] == 'item-detail') {
        itemId = segments[2];
      }
    }

    if (itemId.isEmpty) {
      setState(() => loading = false);
      return;
    }

    Future.wait([fetchItem(), fetchLoans()]);
  }

  Future<void> fetchItem() async {
    try {
      final data = await ApiService.get('/items/$itemId');
      if (!mounted) return;
      setState(() {
        item = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error ambil item: $e');
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  Future<void> fetchLoans() async {
    try {
      final allLoans = await ApiService.getAllLoans();

      final relatedLoans = allLoans.where((loan) {
      final loanItemId = loan.item?.id.trim().toLowerCase();
      final currentItemId = widget.itemId?.trim().toLowerCase();
      return loanItemId == currentItemId;
    }).toList();


      setState(() {
        loans = relatedLoans;
      });
    } catch (e) {
      print('❌ Gagal ambil loans: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (item == null) {
      return const Scaffold(
        body: Center(child: Text('Data item tidak ditemukan.')),
      );
    }

    final pending = loans.where((l) => l.status == 'pending').toList();
    final borrowed = loans.where((l) => l.status == 'approved').toList();
    final returned = loans.where((l) => l.status == 'returned').toList();
    final rejected = loans.where((l) => l.status == 'rejected').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(item!['name'] ?? 'Detail Item'),
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item!['gambar_url'] != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item!['gambar_url'],
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image, size: 100),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  item!['name'] ?? '-',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 12),
                _infoTile('Kode Barang', item!['kode_barang']),
                _infoTile('Kategori', item!['kategori']),
                _infoTile('Kondisi', item!['kondisi']),
                _infoTile('Harga', 'Rp ${item!['harga'] ?? 0}'),
                _infoTile('Lokasi', item!['lokasi']),
                _infoTile('Catatan', item!['notes']),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  "Riwayat Peminjaman",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333)),
                ),
                const SizedBox(height: 12),
                if (loans.isEmpty)
                  const Text(
                    "Belum ada riwayat peminjaman.",
                    style: TextStyle(color: Colors.black54),
                  ),
                if (pending.isNotEmpty)
                  _loanSection("🕓 Pending", Colors.orange, pending),
                if (borrowed.isNotEmpty)
                  _loanSection("📦 Borrowed", Colors.green, borrowed),
                if (returned.isNotEmpty)
                  _loanSection("✅ Returned", Colors.blue, returned),
                if (rejected.isNotEmpty)
                  _loanSection("❌ Rejected", Colors.red, rejected),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? '-',
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loanSection(String title, Color color, List<Loan> loans) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        ...loans.map((loan) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: Icon(Icons.person, color: color),
              title: Text(loan.userName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tanggal Pinjam: ${loan.loanDate}'),
                  if (loan.returnDate != null)
                    Text('Tanggal Kembali: ${loan.returnDate}'),
                ],
              ),
              trailing: Text(
                loan.status.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
