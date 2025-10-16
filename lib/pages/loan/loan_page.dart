import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:inventaris_flutter/models/loan.dart';
import 'package:inventaris_flutter/services/api_service.dart';
import 'loan_form_page.dart';
import 'package:inventaris_flutter/pages/loan/loan_detail_page.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LoanPage extends StatefulWidget {
  const LoanPage({Key? key}) : super(key: key);

  @override
  State<LoanPage> createState() => _LoanPageState();
}

class _LoanPageState extends State<LoanPage> {
  late Future<List<Loan>> loans;
  String role = '';
  String currentUserId = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    loans = ApiService.getLoans();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      role = prefs.getString('role') ?? '';
      currentUserId = prefs.getString('user_id') ?? '';

      debugPrint('🔹 Current user: $role | ID: $currentUserId');

    });
  }

  Future<void> _refresh() async {
    setState(() {
      loans = ApiService.getLoans();
    });
  }

  // ----------- DIALOG APPROVE -----------
  Future<void> _showApproveDialog(Loan loan) async {
    final picker = ImagePicker();
    File? imageFile;
    Uint8List? imageBytes;
    final reasonCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setStateDialog) {
        return AlertDialog(
          title: const Text("Approve Loan"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: "Alasan (opsional)"),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                icon: const Icon(Icons.image),
                label: const Text("Pilih Gambar"),
                onPressed: () async {
                  final picked = await picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    if (kIsWeb) {
                      final bytes = await picked.readAsBytes();
                      setStateDialog(() {
                        imageBytes = bytes;
                        imageFile = null;
                      });
                    } else {
                      setStateDialog(() {
                        imageFile = File(picked.path);
                        imageBytes = null;
                      });
                    }
                  }
                },
              ),
              if (imageFile != null || imageBytes != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: kIsWeb
                      ? Image.memory(imageBytes!, height: 100)
                      : Image.file(imageFile!, height: 100),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                if (imageFile == null && imageBytes == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Gambar wajib diunggah")),
                  );
                  return;
                }
                await ApiService.approveLoan(
                  loan.id,
                  reason: reasonCtrl.text,
                  imageFile: imageFile,
                  imageBytes: imageBytes,
                );
                Navigator.pop(context);
                _refresh();
              },
              child: const Text("Approve"),
            ),
          ],
        );
      }),
    );
  }

  // ----------- DIALOG REJECT -----------
  Future<void> _showRejectDialog(Loan loan) async {
    final reasonCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Reject Loan"),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(labelText: "Alasan (wajib)"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              if (reasonCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Alasan wajib diisi")),
                );
                return;
              }
              await ApiService.rejectLoan(
                loan.id,
                alasanAdmin: reasonCtrl.text,  '',
              );
              Navigator.pop(context);
              _refresh();
            },
            child: const Text("Reject"),
          ),
        ],
      ),
    );
  }

  // ----------- DIALOG RETURNED -----------
  Future<void> _showReturnDialog(Loan loan) async {
    String? selectedCondition;
    DateTime now = DateTime.now();
    String today = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setStateDialog) {
        return AlertDialog(
          title: const Text("Return Loan"),
          content: DropdownButtonFormField<String>(
            value: selectedCondition,
            items: const [
              DropdownMenuItem(value: "Normal", child: Text("Normal")),
              DropdownMenuItem(value: "Layak", child: Text("Layak")),
              DropdownMenuItem(value: "Tidak Layak", child: Text("Tidak Layak")),
              DropdownMenuItem(value: "Rusak", child: Text("Rusak")),
            ],
            onChanged: (v) => setStateDialog(() => selectedCondition = v),
            decoration: const InputDecoration(labelText: "Kondisi Barang"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              onPressed: () async {
                if (selectedCondition == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pilih kondisi barang")),
                  );
                  return;
                }
                await ApiService.returnedLoan(
                  loan.id,
                  kondisi: selectedCondition!,
                  returnDate: today, 
                );
                Navigator.pop(context);
                _refresh();
              },
              child: const Text("Return"),
            ),
          ],
        );
      }),
    );
  }
  

  // ----------- STATUS COLOR -----------
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'approved': return Colors.green;
      case 'borrowed': return Colors.blueGrey;
      case 'returned': return Colors.blue;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  Widget _buildLoanTile(Loan loan) {
  print('📦 Loan ${loan.kode} punya user: ${loan.userId}');
  print('🧍‍♂️ Current user: $currentUserId');
  final s = loan.status.toLowerCase();
  final actions = <Widget>[
    if (role == 'admin' && s == 'pending') ...[
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: const StadiumBorder()),
        onPressed: () => _showApproveDialog(loan),
        child: const Text("Approve"),
      ),
      const SizedBox(width: 8),
      ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: const StadiumBorder()),
        onPressed: () => _showRejectDialog(loan),
        child: const Text("Reject"),
      ),
    ],
    if (role == 'pegawai' && (s == 'approved' || s == 'borrowed')) ...[
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: loan.userId == currentUserId
              ? Colors.orange // ✅ aktif
              : Colors.grey,   // ❌ nonaktif
          shape: const StadiumBorder(),
        ),
        onPressed: loan.userId == currentUserId
            ? () => _showReturnDialog(loan)
            : null, // ❌ nonaktif kalau bukan peminjam
        child: const Text("Returned"),
      ),
    ],

    // 👉 Tambahan tombol DETAIL
    ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        shape: const StadiumBorder(),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LoanDetailPage(loan: loan),
          ),
        );
      },
      child: const Text("Detail"),
    ),
  ];

    return Card(
      child: ListTile(
        title: Text("${loan.kode} - ${loan.itemName}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Peminjam : ${loan.userName}"),
            Text("Tanggal  : ${loan.loanDate}"),
            Text("Dikembalikan: ${loan.returnDate ?? '-'}"),
            if (loan.kondisi != null) Text("Kondisi: ${loan.kondisi}"),
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(children: actions),
              ),
          ],
        ),
        trailing: Text(
          loan.status.toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.bold, color: _statusColor(loan.status)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    role = (args?['role'] ?? '').toString().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Peminjaman")),
      body: FutureBuilder<List<Loan>>(
        future: loans,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text("Error: ${snap.error}"));
          final data = snap.data ?? [];
          if (data.isEmpty) return const Center(child: Text("Belum ada peminjaman"));
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (_, i) => _buildLoanTile(data[i]),
            ),
          );
        },
      ),
      floatingActionButton: role == 'pegawai'
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const LoanFormPage()));
                _refresh();
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
