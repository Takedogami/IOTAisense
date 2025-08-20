import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrCodeScannerPage extends StatefulWidget {
  const QrCodeScannerPage({super.key});

  @override
  State<QrCodeScannerPage> createState() => _QrCodeScannerPageState();
}

class _QrCodeScannerPageState extends State<QrCodeScannerPage> {
  bool _scanned = false;
  final MobileScannerController cameraController = MobileScannerController();

  Future<void> connectToDevice(String deviceId) async {
    try {
      final device = BluetoothDevice.fromId(deviceId);
      await device.connect(autoConnect: false);
      debugPrint("✅ Conectado com sucesso ao dispositivo: $deviceId");

      if (mounted) Navigator.of(context).pop(device);
    } catch (e) {
      debugPrint("❌ Erro ao conectar ao dispositivo: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao conectar ao dispositivo')),
        );
      }
    }
  }

  void _onDetect(BarcodeCapture barcodeCapture) async {
    if (_scanned) return;

    final List<Barcode> barcodes = barcodeCapture.barcodes;
    if (barcodes.isEmpty) return;

    final scannedText = barcodes.first.rawValue;
    if (scannedText == null || scannedText.isEmpty) {
      debugPrint("⚠️ QR Code vazio");
      return;
    }

    setState(() => _scanned = true);
    debugPrint("📷 QR Code lido: $scannedText");

    await Future.delayed(const Duration(milliseconds: 500));

    await connectToDevice(scannedText);
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR Code')),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: cameraController,
              onDetect: _onDetect,
            ),
          ),
          const Expanded(
            flex: 1,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Aponte a câmera para o QR Code do dispositivo BLE',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
