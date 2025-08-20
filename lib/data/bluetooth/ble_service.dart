import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  void startScan({List<Guid> withServices = const []}) {
    FlutterBluePlus.startScan(
      withServices: withServices,
      continuousUpdates: true,
    );
  }

  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

Future<void> connectToDevice(BluetoothDevice device) async {
  final state = await device.connectionState.first;
  if (state == BluetoothConnectionState.connected) {
    print("Dispositivo já está conectado");
    return;
  }

  try {
    print("Tentando conectar...");
    await device.connect(timeout: const Duration(seconds: 10));
    print("Conectado!");
    await device.requestMtu(517);
  } catch (e) {
    print("Erro ao conectar: $e");
    rethrow;
  }
}


  Future<void> disconnectFromDevice(BluetoothDevice device) async {
    await device.disconnect();
  }

  Stream<BluetoothConnectionState> getDeviceState(BluetoothDevice device) {
    return device.connectionState;
  }

  Future<List<BluetoothService>> discoverServices(BluetoothDevice device) async {
    return await device.discoverServices();
  }

  Future<void> writeJson({
    required BluetoothCharacteristic characteristic,
    required Map<String, dynamic> jsonMap,
  }) async {
    final jsonString = jsonEncode(jsonMap);
    final encoded = utf8.encode(jsonString);
    await characteristic.write(encoded, withoutResponse: false);
  }

  Future<void> writeRaw({
    required BluetoothCharacteristic characteristic,
    required String value,
  }) async {
    final encoded = utf8.encode(value);
    await characteristic.write(encoded, withoutResponse: false);
  }

  Future<String> readAsString(BluetoothCharacteristic characteristic) async {
    final bytes = await characteristic.read();
    return utf8.decode(bytes);
  }

  Future<void> setNotify(BluetoothCharacteristic characteristic, bool enable) async {
    await characteristic.setNotifyValue(enable);
  }
}
