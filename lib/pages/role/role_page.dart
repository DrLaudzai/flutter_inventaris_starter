import 'package:flutter/material.dart';
import '../../models/role.dart';
import '../../services/api_service.dart';
import 'role_form_page.dart';

class RolePage extends StatefulWidget {
  const RolePage({Key? key}) : super(key: key);

  @override
  State<RolePage> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  late Future<List<Role>> roles;

  @override
  void initState() {
    super.initState();
    roles = ApiService.getRoles();
  }


  void _loadRoles() {
    setState(() {
      roles = ApiService.getRoles();
    });
  }

  Future<void> _deleteRole(String id) async {
    await ApiService.deleteRole(id);
    _loadRoles();
  }

  Future<void> _openForm({Role? role}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoleFormPage(role: role)),
    );
    if (result == true) _loadRoles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Role')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Role>>(
        future: roles,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData || snap.data!.isEmpty) {
            return const Center(child: Text('Belum ada role'));
          }

          final data = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final role = data[i];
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
                      color: Colors.deepPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.people,
                        size: 36, color: Colors.deepPurple),
                  ),
                  title: Text(
                    role.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "Jumlah pengguna: ${role.usersCount}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => _openForm(role: role),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteRole(role.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      ),
    );  
  }
}