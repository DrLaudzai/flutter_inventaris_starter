import 'package:flutter/material.dart';
import 'package:inventaris_flutter/models/item.dart';
import 'package:inventaris_flutter/services/api_service.dart';

class LoanFormPage extends StatefulWidget {
  const LoanFormPage({Key? key}) : super(key: key);

  @override
  State<LoanFormPage> createState() => _LoanFormPageState();
}

class _LoanFormPageState extends State<LoanFormPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedItemId;
  DateTime? _selectedDate;
  final TextEditingController _alasanCtrl = TextEditingController();
  bool _loading = false;
  List<Item> _items = [];

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    try {
      final items = await ApiService.getItems();

      // filter hanya item yang tidak sedang dipinjam
      // asumsi ada field isBorrowed di model Item
      final available = items.where((i) => !i.isBorrowed).toList();

      setState(() => _items = available);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat barang: $e')),
      );
    }
  }
  

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedItemId == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua field')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService.createLoan(
        itemId: _selectedItemId!,
        loanDate: _selectedDate!,
        alasan: _alasanCtrl.text,
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat loan: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pinjam Barang')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedItemId,
                      items: _items
                          .map((item) => DropdownMenuItem(
                                value: item.id,
                                child: Text(item.name),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedItemId = v),
                      decoration: const InputDecoration(
                        labelText: 'Pilih Barang',
                      ),
                      validator: (v) =>
                          v == null ? 'Pilih barang terlebih dahulu' : null,
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text(_selectedDate == null
                          ? 'Pilih Tanggal'
                          : 'Tanggal: ${_selectedDate!.toLocal().toString().split(' ')[0]}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    ),
                    TextFormField(
                      controller: _alasanCtrl,
                      decoration: const InputDecoration(labelText: 'Alasan'),
                      maxLines: 3,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Alasan harus diisi' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
