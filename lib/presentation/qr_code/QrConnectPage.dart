import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class QrConnectPage extends StatefulWidget {
  const QrConnectPage({super.key});

  @override
  State<QrConnectPage> createState() => _QrConnectPageState();
}

class _QrConnectPageState extends State<QrConnectPage> {
  bool _isConnecting = false;
  String _status = 'Aguardando QR Code...';
  final MobileScannerController cameraController = MobileScannerController();

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.bluetooth.request();
    await Permission.location.request();
  }

  void _onDetect(BarcodeCapture barcodeCapture) async {
    if (_isConnecting) return;

    final List<Barcode> barcodes = barcodeCapture.barcodes;
    if (barcodes.isEmpty) return;

    final deviceName = barcodes.first.rawValue;
    if (deviceName == null || deviceName.isEmpty) {
      setState(() {
        _status = 'QR Code inválido';
      });
      return;
    }

    setState(() {
      _isConnecting = true;
      _status = 'Procurando dispositivo BLE...';
    });

    try {
      FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

      final subscription = FlutterBluePlus.scanResults.listen((results) async {
        for (var result in results) {
          if (result.device.name == deviceName) {
            log('Dispositivo encontrado: ${result.device.name}');
            await FlutterBluePlus.stopScan();

            await result.device.connect();
            setState(() {
              _status = 'Conectado a $deviceName';
            });

            await Future.delayed(const Duration(seconds: 2));
            if (mounted) Navigator.pop(context, result.device);
            break;
          }
        }
      });

      await Future.delayed(const Duration(seconds: 6));
      await FlutterBluePlus.stopScan();

      setState(() {
        if (_status != 'Conectado a $deviceName') {
          _status = 'Dispositivo não encontrado';
          _isConnecting = false;
        }
      });

      await subscription.cancel();
    } catch (e) {
      log('Erro: $e');
      setState(() {
        _status = 'Erro ao conectar';
        _isConnecting = false;
      });
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Conectar por QR Code'),
        backgroundColor: Colors.blueGrey[900],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: cameraController,
              onDetect: _onDetect,
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                _status,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
