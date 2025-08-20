import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:hive/hive.dart';
import '../../data/equipment_model.dart';
import '../../data/bluetooth/ble_service.dart';
import 'ble_name_register_page.dart';

class BleConfigMasterPage extends StatefulWidget {
  final BluetoothDevice device;
  final BleService bleService;

  const BleConfigMasterPage({
    Key? key,
    required this.device,
    required this.bleService,
  }) : super(key: key);

  @override
  State<BleConfigMasterPage> createState() => _BleConfigMasterPageState();
}

class _BleConfigMasterPageState extends State<BleConfigMasterPage> {
  Box<EquipmentModel> get equipmentBox => Hive.box<EquipmentModel>('equipments');

  @override
  Widget build(BuildContext context) {
    final deviceName = widget.device.name.isNotEmpty
        ? widget.device.name
        : widget.device.remoteId.toString();

    return Scaffold(
      appBar: AppBar(
        title: Text("Configurar $deviceName"),
        backgroundColor: Colors.blueGrey[900],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Dispositivo selecionado: $deviceName"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BleNameRegisterPage(
                      device: widget.device,
                      bleService: widget.bleService,
                    ),
                  ),
                );
              },
              child: const Text("Registrar Nome do Equipamento"),
            ),
          ],
        ),
      ),
    );
  }
}
