class Kode {
  final String id;
  final String kode;
  final int jumlah;
  final int jumlahRusak;
  final int jumlahDipinjam;

  Kode({
    required this.id,
    required this.kode,
    required this.jumlah,
    required this.jumlahRusak,
    required this.jumlahDipinjam,
  });

  factory Kode.fromJson(Map<String, dynamic> json) {
    return Kode(
      id: json['id'],
      kode: json['kode'],
      jumlah: json['jumlah'] ?? 0,
      jumlahRusak: json['jumlah_rusak'] ?? 0,
      jumlahDipinjam: json['jumlah_dipinjam'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode': kode,
      // jumlah, rusak, dipinjam → readonly dari backend
    };
  }
}
