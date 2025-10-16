import 'item.dart';

class Loan {
  final String id;
  final String itemId;         // 🆕 ini penting untuk filter
  final String kode;           
  final String itemName;       
  final String userId;
  final String userName;
  final String loanDate;
  final String status;
  final String? alasanAdmin;
  final String? alasan;
  final String? imageUrl;
  final String? returnDate;
  final String? kondisi;

  final Item? item;

  Loan({
    required this.id,
    required this.itemId,      // 🆕
    required this.kode,
    required this.itemName,
    required this.userId,
    required this.userName,
    required this.loanDate,
    required this.status,
    this.alasanAdmin,
    this.imageUrl,
    this.returnDate,
    this.kondisi,
    this.item,
    this.alasan,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    final itemJson = json['item'];
    return Loan(
      id: json['id'].toString(),
      itemId: json['item_id']?.toString() ?? '', // 🆕 ambil dari JSON
      kode: itemJson?['kode'] ?? '',
      itemName: itemJson?['name'] ?? '',
      userId: json['user']?['id']?.toString() ?? '',
      userName: json['user']?['name'] ?? '',
      loanDate: json['loan_date'] ?? '',
      status: json['status'] ?? '',
      alasanAdmin: json['alasan_admin'],
      alasan: json['alasan'],
      imageUrl: json['gambar_url'],
      returnDate: json['return_date'],
      kondisi: itemJson?['kondisi'],
      item: itemJson != null ? Item.fromJson(itemJson) : null,
    );
  }

  get returnedAt => null;

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "item_id": itemId,        // 🆕 tambahkan ke toJson
      "kode": kode,
      "item_name": itemName,
      "user_id": userId,
      "user_name": userName,
      "loan_date": loanDate,
      "status": status,
      "alasan_admin": alasanAdmin,
      "alasan": alasan,
      "image_url": imageUrl,
      "return_date": returnDate,
      "kondisi": kondisi,
      "item": item?.toJson(),
    };
  }
}
