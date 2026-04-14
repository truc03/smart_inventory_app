import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/firebase_service.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final FirebaseService _firebaseService = FirebaseService();
  bool isScanning = true;

  void _showAddDialog(String code) {
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: "1");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text("Quét mã: $code"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController, 
              decoration: const InputDecoration(labelText: "Tên sản phẩm"),
              autofocus: true,
            ),
            TextField(
              controller: qtyController,
              decoration: const InputDecoration(labelText: "Số lượng"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await _firebaseService.addProduct({
                  'name': nameController.text.trim(),
                  'barcode': code.trim(),
                  'quantity': int.tryParse(qtyController.text) ?? 1,
                });
                if (mounted) {
                  Navigator.pop(context); 
                  Navigator.pop(context); 
                }
              }
            },
            child: const Text("Lưu kho"),
          ),
        ],
      ),
    ).then((_) => setState(() => isScanning = true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quét mã vạch")),
      body: MobileScanner(
        onDetect: (capture) {
          if (isScanning && capture.barcodes.isNotEmpty) {
            setState(() => isScanning = false);
            final String code = capture.barcodes.first.rawValue ?? "";
            _showAddDialog(code);
          }
        },
      ),
    );
  }
}