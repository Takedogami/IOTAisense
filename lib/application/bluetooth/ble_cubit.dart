import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../data/bluetooth/ble_service.dart';

class BleState {
  final List<ScanResult> devices;
  final bool scanning;

  BleState({this.devices = const [], this.scanning = false});

  BleState copyWith({List<ScanResult>? devices, bool? scanning}) {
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
        if (!updated.any((d) => d.device.remoteId == scanResult.device.remoteId)) {
          updated.add(scanResult);
        }
      }
      emit(state.copyWith(devices: updated));
    });
  }

  void stopScan() async {
    await bleService.stopScan();
    emit(state.copyWith(scanning: false));
  }
}
