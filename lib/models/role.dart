class Role {
  final String id;
  final String name;
  final int usersCount;

  Role({
    required this.id,
    required this.name,
    required this.usersCount,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'].toString(),        // pastikan selalu String
      name: json['name'] ?? '',
      usersCount: json['users_count'] is int
          ? json['users_count']
          : int.tryParse(json['users_count'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'users_count': usersCount,
    };
  }
}
