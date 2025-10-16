import 'dart:io' show File;
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class UploadPreview extends StatefulWidget {
  const UploadPreview({Key? key}) : super(key: key);

  @override
  _UploadPreviewState createState() => _UploadPreviewState();
}

class _UploadPreviewState extends State<UploadPreview> {
  File? _imageFile;         // untuk Android/iOS
  Uint8List? _imageBytes;   // untuk Web

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      if (kIsWeb) {
        // 🌐 Web pakai bytes
        setState(() {
          _imageBytes = result.files.first.bytes;
        });
      } else {
        // 📱 Mobile pakai File
        setState(() {
          _imageFile = File(result.files.single.path!);
        });
      }
    }
  }

  Widget _buildImagePreview() {
    if (kIsWeb) {
      if (_imageBytes != null) {
        return Image.memory(_imageBytes!, width: 200, height: 200, fit: BoxFit.cover);
      }
    } else {
      if (_imageFile != null) {
        return Image.file(_imageFile!, width: 200, height: 200, fit: BoxFit.cover);
      }
    }
    return const Text("Belum ada gambar dipilih");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Preview (Hybrid)")),
      body: Center(child: _buildImagePreview()),
      floatingActionButton: FloatingActionButton(
        onPressed: _pickImage,
        child: const Icon(Icons.upload),
      ),
    );
  }
}
