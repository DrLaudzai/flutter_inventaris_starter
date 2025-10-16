import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:inventaris_flutter/models/loan.dart';
import 'package:inventaris_flutter/models/item.dart';

class LoanDetailPage extends StatelessWidget {
  final Loan loan;
  const LoanDetailPage({super.key, required this.loan});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'borrowed':
        return Colors.blueGrey;
      case 'returned':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatTanggal(String? date) {
    if (date == null || date.isEmpty) return '-';
    try {
      final dt = DateTime.parse(date).toLocal();
      return DateFormat('dd MMMM yyyy').format(dt);
    } catch (e) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Item? item = loan.item;
    final String baseUrl = 'http://127.0.0.1:8000'; // 🔧 base URL backend

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Peminjaman ${loan.kode}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- Header ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        loan.itemName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Chip(
                      backgroundColor: _statusColor(loan.status),
                      label: Text(
                        loan.status.toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ---------- Detail Peminjaman ----------
                _buildInfo(
                  'Barang',
                  item != null
                      ? '${item.kodeBarang} - ${loan.itemName}'
                      : loan.itemName,
                ),
                _buildInfo('Peminjam', loan.userName),
                _buildInfo('Jumlah',
                    (item!.jumlah > 0) ? item.jumlah.toString() : '1'),
                _buildInfo('Tanggal Pinjam', _formatTanggal(loan.loanDate)),
                _buildInfo(
                  'Tanggal Kembali',
                  loan.returnDate?.isNotEmpty == true
                      ? _formatTanggal(loan.returnDate)
                      : 'Belum dikembalikan',
                ),
                _buildInfo('Kondisi Barang', loan.kondisi ?? '-'),
                _buildInfo('Alasan Peminjaman', loan.alasan ?? '-'),

                // ---------- Bukti Gambar ----------
                const SizedBox(height: 8),
                  if (loan.imageUrl != null && loan.imageUrl!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Bukti Gambar',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        loan.imageUrl!.startsWith('http')
                            ? loan.imageUrl!
                            : '$baseUrl${loan.imageUrl}',
                        height: 140, // ✅ ukuran pas
                        width: MediaQuery.of(context).size.width * 0.7, // ✅ lebar 70%
                        fit: BoxFit.contain, // ✅ biar proporsional
                        alignment: Alignment.centerLeft, // ✅ posisinya kayak semula
                        errorBuilder: (_, __, ___) =>
                            const Text('Gambar Barang tidak tersedia'),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    const Text('Gambar tidak tersedia'),
                  ],

                // ---------- Detail Item ----------
                const SizedBox(height: 24),
                const Divider(),
                const Text(
                  'Detail Barang',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...[
                  _buildInfo('Kode Barang', item.kodeBarang),
                  _buildInfo('Kategori', item.kategori),
                  _buildInfo('Jumlah',
                      (item.jumlah > 0) ? item.jumlah.toString() : '1'),
                  _buildInfo('Harga', 'Rp ${item.harga}'),
                  _buildInfo('Lokasi', item.lokasi),
                  _buildInfo('Kondisi', item.kondisi),
                  if (item.createdAt != null)
                    _buildInfo('Tanggal Dibuat', _formatTanggal(item.createdAt)),
                  if (item.updatedAt != null)
                    _buildInfo(
                        'Terakhir Diperbarui', _formatTanggal(item.updatedAt)),
                  if (item.notes?.isNotEmpty == true)
                    _buildInfo('Catatan', item.notes!),

                  // ---------- Gambar Barang ----------
                  const SizedBox(height: 12),
                  const Text(
                    'Gambar Barang',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                    if (item.gambarUrl?.isNotEmpty == true)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          item.gambarUrl!,
                          height: 140,
                          width: MediaQuery.of(context).size.width * 0.7,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft, // ✅ kiri aja
                          errorBuilder: (_, __, ___) =>
                              const Text('Gambar Barang tidak tersedia'),
                        ),
                      )
                    else
                      const Text('Gambar Barang tidak tersedia'),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          const Text(
            ' : ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              (value != null && value.isNotEmpty) ? value : '-',
              style: const TextStyle(fontSize: 16),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
