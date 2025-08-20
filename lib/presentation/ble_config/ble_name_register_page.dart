import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/bluetooth/ble_service.dart';

class BleNameRegisterPage extends StatefulWidget {
  final BluetoothDevice device;
  final BleService bleService;

  const BleNameRegisterPage({
    super.key,
    required this.device,
    required this.bleService,
  });

  @override
  State<BleNameRegisterPage> createState() => _BleNameRegisterPageState();
}

class _BleNameRegisterPageState extends State<BleNameRegisterPage> {
  BluetoothCharacteristic? _nameCharacteristic;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _discoverCharacteristics();
  }

  Future<void> _discoverCharacteristics() async {
    final services = await widget.bleService.discoverServices(widget.device);
    for (var service in services) {
      for (var c in service.characteristics) {
        if (c.uuid.toString().toUpperCase() == '0000FF04-0000-1000-8000-00805F9B34FB') {
          _nameCharacteristic = c;
          await widget.bleService.setNotify(c, true);
          break;
        }
      }
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _writeName(String name) async {
    if (_nameCharacteristic != null) {
      await widget.bleService.writeRaw(
        characteristic: _nameCharacteristic!,
        value: name,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome atualizado com sucesso!')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF1A2E3B);
    const fieldColor = Color(0xFF2E3E4E);
    const textColor = Colors.white;
    const buttonColor = Color(0xFF0078D4);
    const buttonShadow = Color(0xFF005A9E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Registrar Nome', style: GoogleFonts.openSans()),
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.device.platformName ?? widget.device.remoteId.toString(),
              style: GoogleFonts.openSans(color: textColor, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: textColor),
              decoration: InputDecoration(
                labelText: 'Novo Nome',
                labelStyle: GoogleFonts.openSans(color: textColor),
                filled: true,
                fillColor: fieldColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: _writeName,
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _writeName(_nameController.text),
              child: Ink(
                height: 48,
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: buttonShadow.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Enviar',
                    style: GoogleFonts.openSans(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
