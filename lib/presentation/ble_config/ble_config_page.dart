import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';

class BleNameRegisterPage extends StatefulWidget {
  const BleNameRegisterPage({super.key});

  @override
  State<BleNameRegisterPage> createState() => _BleNameRegisterPageState();
}

class _BleNameRegisterPageState extends State<BleNameRegisterPage> {
  List<ScanResult> results = [];
  BluetoothDevice? selectedDevice;
  final customNameController = TextEditingController();
  final nameUuid = Guid("0000FF06-0000-1000-8000-00805F9B34FB");
  final serviceUuid = Guid("0000180D-0000-1000-8000-00805F9B34FB");

  void startScan() async {
    results.clear();
    setState(() {});
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
    FlutterBluePlus.scanResults.listen((r) {
      setState(() {
        results = r;
      });
    });
  }

  void connectAndSendName(BluetoothDevice device) async {
    await device.connect();
    final services = await device.discoverServices();

    final service = services.firstWhere((s) => s.uuid == serviceUuid);
    final characteristic = service.characteristics.firstWhere((c) => c.uuid == nameUuid);

    final nameToSend = customNameController.text.trim();
    if (nameToSend.isNotEmpty) {
      await characteristic.write(utf8.encode(nameToSend), withoutResponse: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Nome '$nameToSend' enviado!")),
      );
    }

    await device.disconnect();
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
        title: Text('Registrar Nome do ESP32', style: GoogleFonts.openSans()),
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: startScan,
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
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search, color: Colors.white),
                      SizedBox(width: 8),
                      Text('🔍 Escanear ESPs', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final r = results[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: fieldColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(
                        r.device.name.isNotEmpty ? r.device.name : r.device.id.toString(),
                        style: GoogleFonts.openSans(color: textColor, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text("RSSI: ${r.rssi}", style: GoogleFonts.openSans(color: Colors.white70)),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          selectedDevice = r.device;
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: backgroundColor,
                              title: Text("Nome Personalizado", style: GoogleFonts.openSans(color: textColor)),
                              content: TextField(
                                controller: customNameController,
                                style: const TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  labelText: "Digite o nome",
                                  labelStyle: GoogleFonts.openSans(color: textColor),
                                  filled: true,
                                  fillColor: fieldColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancelar", style: TextStyle(color: Colors.white)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: buttonColor,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    connectAndSendName(r.device);
                                  },
                                  child: const Text("Enviar"),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text("Configurar"),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
