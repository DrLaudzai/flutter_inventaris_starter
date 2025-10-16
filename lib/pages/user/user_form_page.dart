import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/role.dart';
import '../../services/api_service.dart';

class UserFormPage extends StatefulWidget {
  final User? user;

  const UserFormPage({Key? key, this.user}) : super(key: key);

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();

  String? _selectedRole;
  List<Role> _roles = [];

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _nameC.text = widget.user!.name;
      _emailC.text = widget.user!.email;
      if (widget.user!.roles.isNotEmpty) {
        _selectedRole = widget.user!.roles.first; // ambil role pertama
      }
    }
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    try {
      final roles = await ApiService.getRoles(); // ambil dari API
      setState(() => _roles = roles);
    } catch (e) {
      debugPrint("Gagal load roles: $e");
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih role dulu")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      if (widget.user == null) {
        await ApiService.createUser(
          name: _nameC.text.trim(),
          email: _emailC.text.trim(),
          password: _passwordC.text.trim(),
          roles: [_selectedRole!], // API butuh array
        );
      } else {
        await ApiService.updateUser(
          id: widget.user!.id,
          name: _nameC.text.trim(),
          email: _emailC.text.trim(),
          password: _passwordC.text.isNotEmpty ? _passwordC.text.trim() : null,
          roles: [_selectedRole!], res: null,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit User" : "Tambah User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (v) => v == null || v.isEmpty ? "Nama wajib diisi" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailC,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) => v == null || v.isEmpty ? "Email wajib diisi" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordC,
                decoration: InputDecoration(
                  labelText: isEdit ? "Password (opsional)" : "Password",
                ),
                obscureText: true,
                validator: (v) {
                  if (!isEdit && (v == null || v.isEmpty)) {
                    return "Password wajib diisi";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(labelText: "Role"),
                items: _roles
                    .map((role) => DropdownMenuItem(
                          value: role.name,
                          child: Text(role.name),
                        ))
                    .toList(),
                onChanged: (val) {
                  setState(() => _selectedRole = val);
                },
                validator: (v) => v == null ? "Pilih role" : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _save,
                child: Text(_loading ? "Menyimpan..." : "Simpan"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
