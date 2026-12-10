import 'package:sqflite/sqflite.dart';
import '../core/database/database_helper.dart';
import '../models/tugas.dart';

class TugasRepository {
  TugasRepository({
    DatabaseHelper? dbHelper,
    Future<Database> Function()? databaseProvider,
  }) : _databaseProvider =
           databaseProvider ??
           (() => (dbHelper ?? DatabaseHelper.instance).database);

  static const String _tableName = 'tugas';
  static const String _defaultOrderBy = 'is_selesai ASC, tenggat ASC';

  final Future<Database> Function() _databaseProvider;

  Future<Database> get _database => _databaseProvider();

  Future<List<Tugas>> _queryTugas({
    String? where,
    List<Object?>? whereArgs,
    String orderBy = _defaultOrderBy,
    int? limit,
  }) async {
    final db = await _database;
    final result = await db.query(
      _tableName,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
    return result.map(Tugas.fromMap).toList();
  }

  Future<List<Tugas>> getAllTugas() => _queryTugas();

  Future<Tugas?> getTugasById(int id) async {
    final result = await _queryTugas(
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return result.first;
  }

  Future<List<Tugas>> getTugasByMataKuliah(int mataKuliahId) =>
      getTugasTerfilter(mataKuliahId: mataKuliahId);

  Future<List<Tugas>> getTugasByStatus({required bool isSelesai}) =>
      _queryTugas(
        where: 'is_selesai = ?',
        whereArgs: [isSelesai ? 1 : 0],
        orderBy: 'tenggat ASC',
      );

  Future<List<Tugas>> getTugasTerfilter({
    int? mataKuliahId,
    bool? isSelesai,
  }) {
    final conditions = <String>[];
    final args = <Object?>[];

    if (mataKuliahId != null) {
      conditions.add('mata_kuliah_id = ?');
      args.add(mataKuliahId);
    }

    if (isSelesai != null) {
      conditions.add('is_selesai = ?');
      args.add(isSelesai ? 1 : 0);
    }

    return _queryTugas(
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
    );
  }

  Future<int> insertTugas(Tugas tugas) async {
    final db = await _database;
    final data = Map<String, dynamic>.from(tugas.toMap());
    if (tugas.id == null) {
      data.remove('id');
    }
    return db.insert(_tableName, data);
  }

  Future<int> updateTugas(Tugas tugas) async {
    final id = tugas.id;
    if (id == null) {
      throw ArgumentError.notNull('tugas.id');
    }
    final db = await _database;
    final data = Map<String, dynamic>.from(tugas.toMap())..remove('id');
    return db.update(
      _tableName,
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleStatusSelesai(int id, bool isSelesai) async {
    final db = await _database;
    return db.update(
      _tableName,
      {'is_selesai': isSelesai ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTugas(int id) async {
    final db = await _database;
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
