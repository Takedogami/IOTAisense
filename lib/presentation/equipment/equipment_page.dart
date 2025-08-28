import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/bluetooth/ble_service.dart';

class EquipmentPage extends StatefulWidget {
  final BleService bleService;

  const EquipmentPage({super.key, required this.bleService});

  @override
  State<EquipmentPage> createState() => _EquipmentPageState();
}

class _EquipmentPageState extends State<EquipmentPage> {
  BluetoothDevice? connectedDevice;
  bool isConnected = false;
  StreamSubscription<BluetoothConnectionState>? _connectionSub;

  final Guid ssidUuid = Guid("0000FF01-0000-1000-8000-00805F9B34FB");
  final Guid pswdUuid = Guid("0000FF02-0000-1000-8000-00805F9B34FB");
  final Guid brokerUuid = Guid("0000FF03-0000-1000-8000-00805F9B34FB");

  BluetoothCharacteristic? ssidChar;
  BluetoothCharacteristic? pswdChar;
  BluetoothCharacteristic? brokerChar;

  final ssidController = TextEditingController();
  final pswdController = TextEditingController();
  final brokerController = TextEditingController();

  String ssidRead = "";
  String pswdRead = "";
  String brokerRead = "";

  @override
  void initState() {
    super.initState();
    widget.bleService.startScan();
  }

  @override
  void dispose() {
    _connectionSub?.cancel();
    widget.bleService.stopScan();
    ssidController.dispose();
    pswdController.dispose();
    brokerController.dispose();
    super.dispose();
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      // Opcional: parar scan para economizar energia ao conectar
      await widget.bleService.stopScan();

      await widget.bleService.connectToDevice(device);
      final services = await widget.bleService.discoverServices(device);

      for (var service in services) {
        for (var char in service.characteristics) {
          if (char.uuid == ssidUuid) ssidChar = char;
          if (char.uuid == pswdUuid) pswdChar = char;
          if (char.uuid == brokerUuid) brokerChar = char;
        }
      }

      if (!mounted) return;
      setState(() {
        connectedDevice = device;
        isConnected = true;
      });

      // Ouvir mudanças no estado de conexão e reagir automaticamente
      _connectionSub?.cancel();
      _connectionSub = device.connectionState.listen((state) async {
        if (state == BluetoothConnectionState.disconnected) {
          // Garante limpeza local quando desconectar por fora (ESP32 ou SO)
          await disconnectDevice(showMessage: false, restartScan: true);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⚠️ Dispositivo desconectado automaticamente')),
          );
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Conectado a ${device.platformName}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao conectar: $e')),
      );
      // Se falhar, retoma o scan para continuar listando dispositivos
      widget.bleService.startScan();
    }
  }

  Future<void> disconnectDevice({bool showMessage = true, bool restartScan = true}) async {
    final device = connectedDevice;
    if (device != null) {
      try {
        await widget.bleService.disconnectFromDevice(device);
      } catch (_) {
        // ignora erro de disconnect repetido
      }
    }

    _connectionSub?.cancel();
    _connectionSub = null;

    if (!mounted) return;
    setState(() {
      connectedDevice = null;
      isConnected = false;
      ssidChar = null;
      pswdChar = null;
      brokerChar = null;
      ssidRead = "";
      pswdRead = "";
      brokerRead = "";
    });

    if (restartScan) {
      widget.bleService.startScan();
    }

    if (showMessage && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🔌 Dispositivo desconectado')),
      );
    }
  }

  Future<void> sendData() async {
    try {
      if (ssidChar != null && ssidController.text.isNotEmpty) {
        await widget.bleService.writeRaw(
          characteristic: ssidChar!,
          value: ssidController.text,
        );
      }
      if (pswdChar != null && pswdController.text.isNotEmpty) {
        await widget.bleService.writeRaw(
          characteristic: pswdChar!,
          value: pswdController.text,
        );
      }
      if (brokerChar != null && brokerController.text.isNotEmpty) {
        await widget.bleService.writeRaw(
          characteristic: brokerChar!,
          value: brokerController.text,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Dados enviados via BLE')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar dados: $e')),
      );
    }
  }

  Future<void> readData() async {
    try {
      if (ssidChar != null) ssidRead = await widget.bleService.readAsString(ssidChar!);
      if (pswdChar != null) pswdRead = await widget.bleService.readAsString(pswdChar!);
      if (brokerChar != null) brokerRead = await widget.bleService.readAsString(brokerChar!);

      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('📥 Dados lidos via BLE')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao ler dados: $e')),
      );
    }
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
        title: Text("Diagnóstico BLE", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          if (isConnected)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => disconnectDevice(),
              tooltip: "Desconectar",
            ),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            bottom: -80,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [buttonColor, buttonShadow],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          isConnected
              ? buildConnectedView(buttonColor, buttonShadow, fieldColor, textColor)
              : buildDeviceList(buttonColor, buttonShadow, textColor),
        ],
      ),
    );
  }

  Widget buildDeviceList(Color color, Color shadow, Color textColor) {
    return StreamBuilder<List<ScanResult>>(
      stream: widget.bleService.scanResults,
      builder: (context, snapshot) {
        final results = snapshot.data ?? [];

        if (results.isEmpty) {
          return const Center(
            child: Text("🔍 Nenhum dispositivo encontrado", style: TextStyle(color: Colors.white)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final result = results[index];
            final device = result.device;

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E3E4E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(
                  device.platformName.isNotEmpty ? device.platformName : "Dispositivo sem nome",
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  device.remoteId.toString(),
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => connectToDevice(device),
                  child: const Text("Conectar"),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildConnectedView(Color color, Color shadow, Color fieldColor, Color textColor) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          Text(
            "Dispositivo conectado: ${connectedDevice?.platformName}",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
          ),
          const SizedBox(height: 16),
          _buildTextField(ssidController, "SSID Wi-Fi", fieldColor, textColor),
          _buildTextField(pswdController, "Senha Wi-Fi", fieldColor, textColor, obscure: true),
          _buildTextField(brokerController, "Broker MQTT", fieldColor, textColor),
          const SizedBox(height: 24),
          _buildButton("Enviar dados", Icons.send, color, shadow, textColor, sendData),
          const SizedBox(height: 16),
          _buildButton("Ler dados do ESP", Icons.download, color, shadow, textColor, readData),
          const SizedBox(height: 24),
          if (ssidRead.isNotEmpty)
            Text("📡 SSID lido: $ssidRead", style: GoogleFonts.poppins(color: textColor)),
          if (pswdRead.isNotEmpty)
            Text("🔐 Senha lida: $pswdRead", style: GoogleFonts.poppins(color: textColor)),
          if (brokerRead.isNotEmpty)
            Text("🌐 Broker lido: $brokerRead", style: GoogleFonts.poppins(color: textColor)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, Color bg, Color textColor, {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: GoogleFonts.poppins(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.white70),
          filled: true,
          fillColor: bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String label, IconData icon, Color color, Color shadowColor, Color textColor, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color, shadowColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
