import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ProductionDatabase {
  static Future<Database> openDB() async {
    final path = join(await getDatabasesPath(), 'production.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            data TEXT,
            inicio TEXT,
            fim TEXT,
            produto TEXT,
            quantidade INTEGER,
            descartada INTEGER,
            operador TEXT,
            observacoes TEXT
          )
        ''');
      },
    );
  }

  static Future<void> insertRecord(Map<String, dynamic> record) async {
    final db = await openDB();
    await db.insert('records', record);
  }

  static Future<List<Map<String, dynamic>>> getRecords() async {
    final db = await openDB();
    return db.query('records', orderBy: 'id DESC');
  }
}
