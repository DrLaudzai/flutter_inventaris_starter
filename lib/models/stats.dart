class Stats {
  final int totalItems;
  final int totalLoans;
  final int totalUsers;

  Stats({
    required this.totalItems,
    required this.totalLoans,
    required this.totalUsers,
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      totalItems: json['total_items'] ?? 0,
      totalLoans: json['total_loans'] ?? 0,
      totalUsers: json['total_users'] ?? 0,
    );
  }
}
