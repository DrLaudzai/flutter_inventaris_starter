import 'dart:typed_data';                      // ✅ untuk web bytes
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ deteksi web
import 'dart:io' as io;                         // ✅ untuk mobile File

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/item.dart';
import '../../models/kode.dart';
import '../../services/api_service.dart';

class ItemFormPage extends StatefulWidget {
  final Item? item;
  const ItemFormPage({Key? key, this.item}) : super(key: key);

  @override
  _ItemFormPageState createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _formKey = GlobalKey<FormState>();

  String? selectedKodeId;
  String? selectedKategori;
  String? selectedKondisi;
  List<Kode> kodes = [];

  final kategoriLainnyaC = TextEditingController();
  final nameC = TextEditingController();
  final hargaC = TextEditingController();
  final lokasiC = TextEditingController();
  final notesC = TextEditingController();

  // 🔹 Gambar: pisah untuk web & mobile
  io.File? _pickedImageFile;        // Mobile
  Uint8List? _pickedImageBytes;     // Web

  final List<String> kategoriList = ["Laptop", "Proyektor", "Printer", "Alat Uji", "Lainnya"];
  final List<String> kondisiList = ["Normal", "Layak", "Tidak Layak", "Rusak"];

  @override
  void initState() {
    super.initState();
    _loadKodes();

    if (widget.item != null) {
      selectedKodeId = widget.item!.kodeId;
      nameC.text = widget.item!.name;

      if (kategoriList.contains(widget.item!.kategori)) {
        selectedKategori = widget.item!.kategori;
      } else {
        selectedKategori = "Lainnya";
        kategoriLainnyaC.text = widget.item!.kategori;
      }

      selectedKondisi = widget.item!.kondisi;
      hargaC.text = widget.item!.harga.toString();
      lokasiC.text = widget.item!.lokasi;
      notesC.text = widget.item!.notes ?? '';
    }
  }

  Future<void> _loadKodes() async {
    final data = await ApiService.getKodes();
    setState(() => kodes = data);
  }

  /// 🔹 Pilih gambar yang mendukung Web & Mobile
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    if (kIsWeb) {
      // Web: baca sebagai bytes
      final bytes = await picked.readAsBytes();
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImageFile = null;
      });
    } else {
      // Mobile: simpan sebagai File
      setState(() {
        _pickedImageFile = io.File(picked.path);
        _pickedImageBytes = null;
      });
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final kategoriValue =
          selectedKategori == "Lainnya" ? kategoriLainnyaC.text : selectedKategori!;

      final item = Item(
        id: widget.item?.id ?? '',
        kodeId: selectedKodeId!,
        name: nameC.text,
        kategori: kategoriValue,
        kondisi: selectedKondisi!,
        harga: int.tryParse(hargaC.text) ?? 0,
        lokasi: lokasiC.text,
        notes: notesC.text,
        kodeBarang: widget.item?.kodeBarang ?? '',
        gambar: widget.item?.gambar,
        kode: '',
        jumlah: widget.item?.jumlah ?? 0,
      );

      bool success;
      if (widget.item == null) {
        success = await ApiService.createItem(
          item,
          imageFile: _pickedImageFile,
          imageBytes: _pickedImageBytes, // kirim bytes bila web
        );
      } else {
        success = await ApiService.updateItem(
          item,
          imageFile: _pickedImageFile,
          imageBytes: _pickedImageBytes,
        );
      }

      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal simpan data")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (_pickedImageBytes != null) {
      preview = Image.memory(_pickedImageBytes!, height: 120); // Web preview
    } else if (_pickedImageFile != null) {
      preview = Image.file(_pickedImageFile!, height: 120);    // Mobile preview
    } else if (widget.item?.gambar != null) {
      preview = Image.network(
        "http://127.0.0.1:8000/storage/${widget.item!.gambar}",
        height: 120,
      );
    } else {
      preview = const SizedBox();
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? "Tambah Item" : "Edit Item")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 🔹 Dropdown pilih kode dari Laravel
              DropdownButtonFormField<String>(
                initialValue: selectedKodeId,
                items: kodes
                    .map((k) => DropdownMenuItem(value: k.id, child: Text(k.kode)))
                    .toList(),
                onChanged: (v) => setState(() => selectedKodeId = v),
                decoration: const InputDecoration(labelText: "Pilih Kode"),
                validator: (v) => v == null ? "Wajib pilih kode" : null,
              ),

              TextFormField(
                controller: nameC,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
              ),

              // 🔹 Dropdown kategori
              DropdownButtonFormField<String>(
                initialValue: selectedKategori,
                items: kategoriList
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => selectedKategori = v),
                decoration: const InputDecoration(labelText: "Kategori"),
                validator: (v) => v == null ? "Pilih kategori" : null,
              ),

              if (selectedKategori == "Lainnya")
                TextFormField(
                  controller: kategoriLainnyaC,
                  decoration: const InputDecoration(labelText: "Kategori Lainnya"),
                  validator: (v) {
                    if (selectedKategori == "Lainnya" && v!.isEmpty) {
                      return "Kategori lainnya wajib diisi";
                    }
                    return null;
                  },
                ),

              // 🔹 Dropdown kondisi
              DropdownButtonFormField<String>(
                initialValue: selectedKondisi,
                items: kondisiList
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => selectedKondisi = v),
                decoration: const InputDecoration(labelText: "Kondisi"),
                validator: (v) => v == null ? "Pilih kondisi" : null,
              ),

              TextFormField(
                controller: hargaC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Harga"),
              ),
              TextFormField(
                controller: lokasiC,
                decoration: const InputDecoration(labelText: "Lokasi"),
              ),
              TextFormField(
                controller: notesC,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Catatan (Notes)"),
              ),

              const SizedBox(height: 10),
              preview,
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Pilih Gambar"),
              ),

              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text("Simpan")),
            ],
          ),
        ),
      )
    );
  }
}
