import '../core/database/database_helper.dart';
import '../models/mata_kuliah.dart';

class MataKuliahRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await _dbHelper.database;
    final result = await db.query('mata_kuliah', orderBy: 'nama_mk ASC');
    return result.map((map) => MataKuliah.fromMap(map)).toList();
  }

  Future<int> insertMataKuliah(MataKuliah mk) async {
    final db = await _dbHelper.database;
    return await db.insert('mata_kuliah', mk.toMap());
  }

  Future<int> updateMataKuliah(MataKuliah mk) async {
    final db = await _dbHelper.database;
    return await db.update(
      'mata_kuliah',
      mk.toMap(),
      where: 'id = ?',
      whereArgs: [mk.id],
    );
  }

  Future<bool> isMataKuliahDipakai(int mataKuliahId) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'tugas',
      where: 'mata_kuliah_id = ?',
      whereArgs: [mataKuliahId],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> deleteMataKuliah(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'mata_kuliah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}