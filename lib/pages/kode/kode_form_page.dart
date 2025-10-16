import 'package:flutter/material.dart';
import '../../models/kode.dart';
import '../../services/api_service.dart';

class KodeFormPage extends StatefulWidget {
  final Kode? kode; // kalau null berarti tambah, kalau ada berarti edit

  const KodeFormPage({super.key, this.kode});

  @override
  State<KodeFormPage> createState() => _KodeFormPageState();
}

class _KodeFormPageState extends State<KodeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.kode != null) {
      _kodeController.text = widget.kode!.kode;
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    super.dispose();
  }

  Future<void> _saveKode() async {
    if (_formKey.currentState!.validate()) {
      if (widget.kode == null) {
        // Tambah kode
        await ApiService.createKode(_kodeController.text);
      } else {
        // Edit kode
        await ApiService.updateKode(widget.kode!.id, _kodeController.text);
      }

      if (mounted) {
        Navigator.pop(context, true); // balik ke halaman sebelumnya
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kode == null ? 'Tambah Kode' : 'Edit Kode'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _kodeController,
                decoration: const InputDecoration(labelText: 'Kode Barang'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kode tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveKode,
                child: Text(widget.kode == null ? 'Simpan' : 'Update'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
