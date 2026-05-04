import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  static Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'system_events.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event TEXT,
            color TEXT,
            time TEXT
          )
        ''');
      },
    );
  }

  // دالة لإضافة حدث جديد
  static Future<void> insertEvent(String event, String color, String time) async {
    final db = await database;
    await db.insert("events", {
      "event": event,
      "color": color,
      "time": time,
    });
  }
}