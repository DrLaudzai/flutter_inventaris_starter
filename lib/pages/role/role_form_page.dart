import 'package:flutter/material.dart';
import '../../models/role.dart';
import '../../services/api_service.dart';

class RoleFormPage extends StatefulWidget {
  final Role? role; // null = tambah, ada = edit
  const RoleFormPage({super.key, this.role});

  @override
  State<RoleFormPage> createState() => _RoleFormPageState();
}

class _RoleFormPageState extends State<RoleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.role != null) {
      _nameCtrl.text = widget.role!.name;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.role == null) {
      await ApiService.createRole(_nameCtrl.text.trim());
    } else {
      await ApiService.updateRole(widget.role!.id, _nameCtrl.text.trim());
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.role == null ? 'Tambah Role' : 'Edit Role'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Role'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(widget.role == null ? 'Simpan' : 'Update'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
