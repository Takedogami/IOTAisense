import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../data/bluetooth/ble_service.dart';

class BleState {
  final List<ScanResult> devices;
  final bool scanning;

  BleState({
    this.devices = const [],
    this.scanning = false,
  });

  BleState copyWith({
    List<ScanResult>? devices,
    bool? scanning,
  }) {
    return BleState(
      devices: devices ?? this.devices,
      scanning: scanning ?? this.scanning,
    );
  }
}

class BleCubit extends Cubit<BleState> {
  final BleService bleService;

  BleCubit(this.bleService) : super(BleState());

  void startScan() {
    bleService.startScan();
    emit(state.copyWith(scanning: true));

    bleService.scanResults.listen((results) {
      final updated = List<ScanResult>.from(state.devices);

      for (var scanResult in results) {
        final exists = updated.any(
          (d) => d.device.remoteId == scanResult.device.remoteId,
        );

        if (!exists) {
          updated.add(scanResult);
        }
      }

      // 🔹 Emite lista atualizada para alimentar a UI (incluindo file tree)
      emit(state.copyWith(devices: updated));
    });
  }

  void stopScan() async {
    await bleService.stopScan();
    emit(state.copyWith(scanning: false));
  }
  void disconnect(BluetoothDevice? device) async {
  if (device == null) return;

  try {
    await device.disconnect();

    // Remove o dispositivo da lista atual
    final updated = state.devices.where((d) => d.device.id != device.id).toList();
    emit(state.copyWith(devices: updated));
  } catch (e) {
    // Você pode logar ou tratar o erro aqui
    print("Erro ao desconectar: $e");
  }
}


  /// 🔹 Função auxiliar que organiza os dispositivos por área
  /// (baseado no nome, id ou metadados do dispositivo)
  Map<String, List<ScanResult>> getDevicesByArea() {
    final Map<String, List<ScanResult>> grouped = {};

    for (var device in state.devices) {
      // Aqui você pode ajustar a lógica para classificar por área:
      // Exemplo: prefixo do nome, parte do ID, ou metadados vindos do ESP32
      final name = device.device.platformName.isNotEmpty
          ? device.device.platformName
          : "Sem Nome";

      // Exemplo simples: agrupa pela primeira palavra do nome
      final area = name.contains("_")
          ? name.split("_").first
          : "Área Desconhecida";

      grouped.putIfAbsent(area, () => []);
      grouped[area]!.add(device);
    }

    return grouped;
  }
}
