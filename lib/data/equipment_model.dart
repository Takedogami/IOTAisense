import 'package:hive/hive.dart';
part 'equipment_model.g.dart';

@HiveType(typeId: 0)
class EquipmentModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String bluetoothId;

  @HiveField(2)
  String area;

  EquipmentModel(this.name, this.bluetoothId, this.area);
}
