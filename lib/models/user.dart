class User {
  final String id;
  final String name;
  final String email;
  final List<String> roles;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
  });

  factory User.fromJson(Map<String, dynamic> json) {
  final rolesJson = json['roles'];

  return User(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    roles: rolesJson is List
        ? rolesJson
            .map((r) => r is Map && r['name'] != null ? r['name'].toString() : '')
            .where((name) => name.isNotEmpty)
            .toList()
        : <String>[], // fallback kalau null / bukan list
  );
}

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "roles": roles,
    };
  }

  static empty() {}
}
