library equipment_model;

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class Equipment {
  final int? dbId;
  final String name;
  final String id;
  final String? area; // pode ser nulo (Sem Área)
  final String deviceId;
  final BluetoothDevice? device;

  Equipment({
    this.dbId,
    required this.name,
    required this.id,
    required this.deviceId,
    this.area,
    this.device,
  });

  factory Equipment.fromBluetoothDevice(
    BluetoothDevice device, {
    String? area, // nulo na primeira vez
  }) {
    final name = device.platformName.isNotEmpty ? device.platformName : "Sem Nome";
    return Equipment(
      name: name,
      id: device.id.id,
      area: area,
      deviceId: device.id.id,
      device: device,
    );
  }

  Equipment copyWith({
    int? dbId,
    String? name,
    String? id,
    String? area,
    String? deviceId,
    BluetoothDevice? device,
  }) {
    return Equipment(
      dbId: dbId ?? this.dbId,
      name: name ?? this.name,
      id: id ?? this.id,
      area: area ?? this.area,
      deviceId: deviceId ?? this.deviceId,
      device: device ?? this.device,
    );
    }

  Map<String, dynamic> toMap() {
    return {
      'dbId': dbId,
      'name': name,
      'id': id,
      'area': area, // pode ir nulo
      'deviceId': deviceId,
    };
  }

  factory Equipment.fromMap(Map<String, dynamic> map) {
    return Equipment(
      dbId: map['dbId'] as int?,
      name: map['name'] as String,
      id: map['id'] as String,
      area: map['area'] as String?, // pode ser nulo
      deviceId: map['deviceId'] as String,
    );
  }
}

class EquipmentArea {
  final int? dbId;
  final String name;
  final List<Equipment> equipments;

  EquipmentArea({
    this.dbId,
    required this.name,
    this.equipments = const [],
  });

  EquipmentArea copyWith({
    int? dbId,
    String? name,
    List<Equipment>? equipments,
  }) {
    return EquipmentArea(
      dbId: dbId ?? this.dbId,
      name: name ?? this.name,
      equipments: equipments ?? this.equipments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dbId': dbId,
      'name': name,
    };
  }

  factory EquipmentArea.fromMap(Map<String, dynamic> map) {
    return EquipmentArea(
      dbId: map['dbId'] as int?,
      name: map['name'] as String,
      equipments: [],
    );
  }
}
