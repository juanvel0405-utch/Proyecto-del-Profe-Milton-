import 'dart:async';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi/windows/sqflite_ffi_setup.dart';

import '../models/audio_item.dart';

class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? database;

  DatabaseHelper._init();

  Future<Database> getDataBase() async {
    if (database != null) {
      return database!;
    } else {
      database = await initDB("playoor.db");
      return database!;
    }
  }

  Future<Database?> initDB(String filePath) async {
    String dbPath, path;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      dbPath = await databaseFactoryFfi.getDatabasesPath();
      path = join(dbPath, filePath);
      return await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(version: 1, onCreate: onCreate),
      );
    }
    if (Platform.isAndroid || Platform.isIOS || Platform.isFuchsia) {
      dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
      return await openDatabase(path, version: 1, onCreate: onCreate);
    }
  }

  FutureOr<void> onCreate (Database db, int version) async{
    return await db.execute("""
    create table audioitem (
    id integer primary key autoincrement,
    title varchar(50) not null,
    artist varchar(50) not null,
    assetPath varchar(100) not null,
    imagePath varchar(100) not null
    );
    """);
  }

  Future<int> getCount() async {
    final db = await getDataBase();
    final count = await db.query('audioitem', columns: ['COUNT(*)']);
    return Sqflite.firstIntValue(count) ?? 0;
  }

  Future<void> insertAudioItems(List<AudioItem> items) async {
    final db = await getDataBase();
    await db.transaction((txn) async {
      for (final item in items) {
        await txn.insert(
          'audioitem',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore, // Ignora si ya existe
        );
      }
    });
  }

  Future<List<AudioItem>> getAllAudioItems() async {
    final db = await getDataBase();
    final List<Map<String, dynamic>> maps = await db.query('audioitem');

    return List.generate(maps.length, (i) {
      return AudioItem.fromMap(maps[i]);
    });
  }



}