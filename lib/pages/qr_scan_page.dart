import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Barang")),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: MobileScanner(
              onDetect: (capture) {
                final barcode = capture.barcodes.first;
                final url = barcode.rawValue;

                if (url != null && !_isNavigating) {
                  setState(() => _isNavigating = true);

                  final itemId = url.split('/').last;
                  print('🆔 Item ID terdeteksi: $itemId');

                  // langsung ke login page dengan argumen map
                  Navigator.pushNamed(
                    context,
                    '/login',
                    arguments: {'id': itemId}, // <- WAJIB map, bukan string
                  ).then((_) {
                    setState(() => _isNavigating = false);
                  });
                }
              },
            ),
          ),
          const Expanded(
            flex: 3,
            child: Center(
              child: Text(
                "Arahkan kamera ke QR untuk membuka detail barang",
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
