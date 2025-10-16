class Item {
  final String id;
  final String kodeId;
  final String kode;
  final String name;
  final String kategori;
  final int jumlah;
  final String kondisi;
  final int harga;
  final String lokasi;
  final String? notes;
  final String? gambar;
  final String? gambarUrl;
  final String? qrPath;
  final String? qrUrl;
  final String kodeBarang;
  final bool isBorrowed;
  final String? createdAt; // ✅ tambahkan ini
  final String? updatedAt; // ✅ tambahkan ini

  Item({
    required this.id,
    required this.kodeId,
    required this.kode,
    required this.name,
    required this.kategori,
    required this.jumlah,
    required this.kondisi,
    required this.harga,
    required this.lokasi,
    this.notes,
    this.gambar,
    this.gambarUrl,
    this.qrPath,
    this.qrUrl,
    required this.kodeBarang,
    this.isBorrowed = false,
    this.createdAt, // ✅ tambahkan
    this.updatedAt, // ✅ tambahkan
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    final kodeRelasi = json['kode_relasi'];
    final prefix = kodeRelasi != null ? (kodeRelasi['kode'] ?? '') : '';
    final nomor = json['kode'] ?? '';

    return Item(
      id: json['id']?.toString() ?? '',
      kodeId: json['kode_id']?.toString() ?? '',
      kode: nomor,
      name: json['name'] ?? '',
      kategori: json['kategori'] ?? '',
      jumlah: int.tryParse(json['jumlah'].toString()) ?? 0,
      kondisi: json['kondisi'] ?? '',
      harga: int.tryParse(json['harga'].toString()) ?? 0,
      lokasi: json['lokasi'] ?? '',
      notes: json['notes'],
      gambar: json['gambar'],
      gambarUrl: json['gambar_url'],
      qrPath: json['qr_path'],
      qrUrl: json['qr_url'],
      kodeBarang: "$prefix$nomor",
      isBorrowed: json['is_borrowed'] ?? false,
      createdAt: json['created_at'], // ✅ ambil dari API
      updatedAt: json['updated_at'], // ✅ ambil dari API
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "kode_id": kodeId,
      "kode": kode,
      "name": name,
      "kategori": kategori,
      "jumlah": jumlah,
      "kondisi": kondisi,
      "harga": harga,
      "lokasi": lokasi,
      "notes": notes,
      "gambar": gambar,
      "gambar_url": gambarUrl,
      "qr_path": qrPath,
      "qr_url": qrUrl,
      "kode_barang": kodeBarang,
      "is_borrowed": isBorrowed,
      "created_at": createdAt, // ✅ sertakan
      "updated_at": updatedAt, // ✅ sertakan
    };
  }
}
