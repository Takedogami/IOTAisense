import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'equipment_model.dart';

class EquipmentDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'equipment.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE equipment_area (
            dbId INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE equipment (
            dbId INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            id TEXT,
            area TEXT,       -- pode ser nulo
            deviceId TEXT,
            areaId INTEGER,  -- pode ser nulo
            FOREIGN KEY (areaId) REFERENCES equipment_area (dbId) ON DELETE CASCADE
          )
        ''');

        // Opcional: índices
        await db.execute('CREATE INDEX IF NOT EXISTS idx_equipment_deviceId ON equipment(deviceId)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_equipment_areaId ON equipment(areaId)');
      },
    );
  }

  // Áreas
  static Future<int> insertArea(EquipmentArea area) async {
    final db = await database;
    return await db.insert('equipment_area', area.toMap());
  }

  static Future<int> insertAreaIfNotExists(String areaName) async {
    final db = await database;
    final existing = await db.query(
      'equipment_area',
      where: 'name = ?',
      whereArgs: [areaName],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return existing.first['dbId'] as int;
    }
    return await db.insert('equipment_area', {'name': areaName});
  }

  static Future<List<EquipmentArea>> getAllAreas() async {
    final db = await database;
    final maps = await db.query('equipment_area', orderBy: 'name ASC');
    List<EquipmentArea> areas = [];
    for (var map in maps) {
      final areaId = map['dbId'] as int;
      final equipments = await getEquipmentsByArea(areaId);
      areas.add(EquipmentArea.fromMap(map).copyWith(equipments: equipments));
    }
    return areas;
  }

  static Future<void> deleteArea(int dbId) async {
    final db = await database;
    await db.delete('equipment_area', where: 'dbId = ?', whereArgs: [dbId]);
  }

  // Equipamentos
  static Future<Equipment?> getEquipmentByDeviceId(String deviceId) async {
    final db = await database;
    final maps = await db.query(
      'equipment',
      where: 'deviceId = ?',
      whereArgs: [deviceId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Equipment.fromMap(maps.first);
  }

  static Future<int> insertEquipment(Equipment equipment, {int? areaId, String? areaName}) async {
    final db = await database;
    return await db.insert('equipment', {
      ...equipment.toMap(),
      'areaId': areaId,       // pode ser nulo
      'area': areaName,       // pode ser nulo, usamos para exibição rápida
    });
  }

  static Future<void> upsertEquipmentByDeviceId(Equipment equipment, {int? areaId, String? areaName}) async {
    final db = await database;
    final existing = await getEquipmentByDeviceId(equipment.deviceId);
    if (existing == null) {
      await insertEquipment(equipment, areaId: areaId, areaName: areaName);
    } else {
      await db.update(
        'equipment',
        {
          'name': equipment.name,
          'id': equipment.id,
          'deviceId': equipment.deviceId,
          'areaId': areaId,
          'area': areaName,
        },
        where: 'dbId = ?',
        whereArgs: [existing.dbId],
      );
    }
  }

  static Future<List<Equipment>> getEquipmentsByArea(int areaId) async {
    final db = await database;
    final maps = await db.query(
      'equipment',
      where: 'areaId = ?',
      whereArgs: [areaId],
      orderBy: 'name ASC',
    );
    return maps.map((map) => Equipment.fromMap(map)).toList();
  }

  static Future<List<Equipment>> getUnassignedEquipments() async {
    final db = await database;
    final maps = await db.query(
      'equipment',
      where: 'areaId IS NULL',
      orderBy: 'name ASC',
    );
    return maps.map((map) => Equipment.fromMap(map)).toList();
  }

  static Future<void> deleteEquipment(int dbId) async {
    final db = await database;
    await db.delete('equipment', where: 'dbId = ?', whereArgs: [dbId]);
  }

  static Future<void> updateEquipmentArea(int equipmentId, int newAreaId, String newAreaName) async {
    final db = await database;
    await db.update(
      'equipment',
      {
        'areaId': newAreaId,
        'area': newAreaName,
      },
      where: 'dbId = ?',
      whereArgs: [equipmentId],
    );
  }

  static Future<void> updateEquipmentName(int equipmentId, String newName) async {
    final db = await database;
    await db.update(
      'equipment',
      {'name': newName},
      where: 'dbId = ?',
      whereArgs: [equipmentId],
    );
  }

  // Consulta composta: Áreas com seus equipamentos + grupo "Sem Área"
  static Future<List<EquipmentArea>> getAllAreasWithEquipments() async {
    final db = await database;

    final areaMaps = await db.query('equipment_area', orderBy: 'name ASC');

    final List<EquipmentArea> areas = [];
    for (var areaMap in areaMaps) {
      final areaId = areaMap['dbId'] as int;
      final equipments = await getEquipmentsByArea(areaId);
      areas.add(
        EquipmentArea(
          dbId: areaId,
          name: areaMap['name'] as String,
          equipments: equipments,
        ),
      );
    }

    // Equipamentos sem área (areaId NULL)
    final unassigned = await getUnassignedEquipments();
    if (unassigned.isNotEmpty) {
      areas.insert(
        0,
        EquipmentArea(
          dbId: null,
          name: 'Sem Área',
          equipments: unassigned,
        ),
      );
    }

    return areas;
  }
}
