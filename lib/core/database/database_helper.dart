import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pengelola_tugas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      create table mata_kuliah (
      id integer primary key autoincrement,
      kode_mk text not null,
      nama_mk text not null,
      dosen text,
      sks integer default 2
      )    
    ''');

    await db.execute('''
      create table tugas(
      id integer primary key autoincrement,
      mata_kuliah_id integer not null,
      judul text not null,
      deskripsi text,
      tenggat text not null,
      prioritas text not null,
      is_selesai integer not null default 0,
      foreign key (mata_kuliah_id) references mata_kuliah (id) on delete restrict
      )
    ''');
  }
}