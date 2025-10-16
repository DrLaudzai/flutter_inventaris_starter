import 'package:flutter/material.dart';
import 'package:inventaris_flutter/models/loan.dart';
import 'package:inventaris_flutter/services/api_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<Loan>> history;

  @override
  void initState() {
    super.initState();
    history = ApiService.getHistory();
  }

  Future<void> _refresh() async {
    setState(() => history = ApiService.getHistory());
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'returned':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildHistoryTile(Loan loan) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text("${loan.kode} - ${loan.itemName}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Peminjam    : ${loan.userName}"),
            Text("Tanggal Pinjam : ${loan.loanDate}"),
            Text("Dikembalikan : ${loan.returnDate ?? '-'}"),
            if (loan.kondisi?.isNotEmpty == true)
              Text("Kondisi      : ${loan.kondisi}"),
            if (loan.status.toLowerCase() == 'rejected' &&
                loan.alasanAdmin?.isNotEmpty == true)
              Text("Alasan Admin : ${loan.alasanAdmin}"),
          ],
        ),
        trailing: Text(
          loan.status.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _statusColor(loan.status),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("History Peminjaman")),
      body: FutureBuilder<List<Loan>>(
        future: history,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Error: ${snap.error}"));
          }
          final data = snap.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text("Belum ada history"));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (_, i) => _buildHistoryTile(data[i]),
            ),
          );
        },
      ),
    );
  }
}
