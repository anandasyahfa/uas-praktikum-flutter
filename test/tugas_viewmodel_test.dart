import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uas_praktikum_flutter/models/tugas.dart';
import 'package:uas_praktikum_flutter/repositories/tugas_repository.dart';
import 'package:uas_praktikum_flutter/viewmodels/tugas_viewmodel.dart';

class _FakeTugasRepository implements TugasRepository {
  _FakeTugasRepository([List<Tugas>? initialData])
    : _items = List<Tugas>.from(initialData ?? const []);

  final List<Tugas> _items;
  int _nextId = 100;

  Completer<List<Tugas>>? loadCompleter;
  Object? loadError;
  Object? writeError;

  @override
  Future<List<Tugas>> getAllTugas() async {
    if (loadCompleter != null) {
      return loadCompleter!.future;
    }
    if (loadError != null) {
      throw loadError!;
    }
    return List<Tugas>.from(_items);
  }

  @override
  Future<Tugas?> getTugasById(int id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<Tugas>> getTugasByMataKuliah(int mataKuliahId) async {
    return _items.where((t) => t.mataKuliahId == mataKuliahId).toList();
  }

  @override
  Future<List<Tugas>> getTugasByStatus({required bool isSelesai}) async {
    return _items.where((t) => t.isSelesai == isSelesai).toList();
  }

  @override
  Future<List<Tugas>> getTugasTerfilter({
    int? mataKuliahId,
    bool? isSelesai,
  }) async {
    return _items.where((t) {
      if (mataKuliahId != null && t.mataKuliahId != mataKuliahId) return false;
      if (isSelesai != null && t.isSelesai != isSelesai) return false;
      return true;
    }).toList();
  }

  @override
  Future<int> insertTugas(Tugas tugas) async {
    if (writeError != null) throw writeError!;
    final id = tugas.id ?? _nextId++;
    _items.add(tugas.copyWith(id: id));
    return id;
  }

  @override
  Future<int> updateTugas(Tugas tugas) async {
    if (writeError != null) throw writeError!;
    final index = _items.indexWhere((t) => t.id == tugas.id);
    if (index == -1) return 0;
    _items[index] = tugas;
    return 1;
  }

  @override
  Future<int> toggleStatusSelesai(int id, bool isSelesai) async {
    if (writeError != null) throw writeError!;
    final index = _items.indexWhere((t) => t.id == id);
    if (index == -1) return 0;
    _items[index] = _items[index].copyWith(isSelesai: isSelesai);
    return 1;
  }

  @override
  Future<int> deleteTugas(int id) async {
    if (writeError != null) throw writeError!;
    final initialLen = _items.length;
    _items.removeWhere((t) => t.id == id);
    return initialLen - _items.length;
  }
}

void main() {
  group('Model Tugas', () {
    test('isLewatTenggatPada membedakan tanggal tanpa jam dan timestamp', () {
      final referensi = DateTime(2026, 12, 10, 14, 30);

      final kemarinDateOnly = Tugas(
        id: 1,
        mataKuliahId: 1,
        judul: 'Tugas Kemarin',
        tenggat: DateTime(2026, 12, 9),
      );
      final hariIniDateOnly = Tugas(
        id: 2,
        mataKuliahId: 1,
        judul: 'Tugas Hari Ini',
        tenggat: DateTime(2026, 12, 10),
      );
      final hariIniSudahLewatJam = Tugas(
        id: 3,
        mataKuliahId: 1,
        judul: 'Tugas Jam Pagi',
        tenggat: DateTime(2026, 12, 10, 9, 0),
      );
      final hariIniBelumLewatJam = Tugas(
        id: 4,
        mataKuliahId: 1,
        judul: 'Tugas Jam Malam',
        tenggat: DateTime(2026, 12, 10, 23, 59),
      );
      final selesaiLampau = Tugas(
        id: 5,
        mataKuliahId: 1,
        judul: 'Tugas Selesai',
        tenggat: DateTime(2026, 12, 1),
        isSelesai: true,
      );

      expect(kemarinDateOnly.isLewatTenggatPada(referensi), isTrue);
      expect(hariIniDateOnly.isLewatTenggatPada(referensi), isFalse);
      expect(hariIniSudahLewatJam.isLewatTenggatPada(referensi), isTrue);
      expect(hariIniBelumLewatJam.isLewatTenggatPada(referensi), isFalse);
      expect(selesaiLampau.isLewatTenggatPada(referensi), isFalse);
    });

    test('copyWith memperbarui field dan mendukung clearDeskripsi', () {
      final awal = Tugas(
        id: 1,
        mataKuliahId: 2,
        judul: 'Awal',
        deskripsi: 'Detail lama',
        tenggat: DateTime(2026, 12, 15),
        prioritas: 'Sedang',
        isSelesai: false,
      );

      final diperbarui = awal.copyWith(
        judul: 'Baru',
        clearDeskripsi: true,
        prioritas: 'Tinggi',
        isSelesai: true,
      );

      expect(diperbarui.id, 1);
      expect(diperbarui.mataKuliahId, 2);
      expect(diperbarui.judul, 'Baru');
      expect(diperbarui.deskripsi, isNull);
      expect(diperbarui.prioritas, 'Tinggi');
      expect(diperbarui.isSelesai, isTrue);
    });
  });

  group('TugasViewModel state & filter', () {
    final now = DateTime(2026, 12, 10, 10, 0);

    List<Tugas> buatSampleData() => [
      Tugas(
        id: 1,
        mataKuliahId: 1,
        judul: 'Laporan Praktikum Mobile',
        deskripsi: 'Buat halaman state provider',
        tenggat: DateTime(2026, 12, 8),
        prioritas: 'Tinggi',
        isSelesai: false,
      ),
      Tugas(
        id: 2,
        mataKuliahId: 1,
        judul: 'Quiz State Management',
        tenggat: DateTime(2026, 12, 15),
        prioritas: 'Sedang',
        isSelesai: false,
      ),
      Tugas(
        id: 3,
        mataKuliahId: 2,
        judul: 'Normalisasi Basis Data',
        deskripsi: 'Diagram ERD',
        tenggat: DateTime(2026, 12, 5),
        prioritas: 'Rendah',
        isSelesai: true,
      ),
    ];

    test('transisi 4 state utama: loading -> berhasil, kosong, dan gagal', () async {
      final completer = Completer<List<Tugas>>();
      final repo = _FakeTugasRepository()..loadCompleter = completer;
      final vm = TugasViewModel(repository: repo, nowProvider: () => now);

      final states = <TugasState>[];
      vm.addListener(() => states.add(vm.state));

      final future = vm.loadTugas();
      expect(vm.isLoading, isTrue);
      expect(vm.state, TugasState.loading);

      completer.complete(buatSampleData());
      await future;
      expect(vm.isBerhasil, isTrue);
      expect(vm.daftarTugas.length, 3);
      expect(states, containsAllInOrder([TugasState.loading, TugasState.berhasil]));

      final emptyRepo = _FakeTugasRepository();
      final emptyVm = TugasViewModel(
        repository: emptyRepo,
        nowProvider: () => now,
      );
      await emptyVm.loadTugas();
      expect(emptyVm.isKosong, isTrue);
      expect(emptyVm.state, TugasState.kosong);

      final errorRepo = _FakeTugasRepository()
        ..loadError = Exception('Koneksi DB gagal');
      final errorVm = TugasViewModel(
        repository: errorRepo,
        nowProvider: () => now,
      );
      await errorVm.loadTugas();
      expect(errorVm.isGagal, isTrue);
      expect(errorVm.state, TugasState.gagal);
      expect(errorVm.errorMessage, contains('Gagal memuat data tugas'));
    });

    test('filter mata kuliah, status, pencarian, dan ringkasan dashboard', () async {
      final repo = _FakeTugasRepository(buatSampleData());
      final vm = TugasViewModel(repository: repo, nowProvider: () => now);
      vm.setPetaNamaMataKuliah({
        1: 'Pemrograman Perangkat Bergerak',
        2: 'Basis Data Lanjut',
      });
      await vm.loadTugas();

      expect(vm.totalTugas, 3);
      expect(vm.jumlahSelesai, 1);
      expect(vm.jumlahBelumSelesai, 2);
      expect(vm.jumlahLewatTenggat, 1);
      expect(vm.daftarTugasLewatTenggat.map((t) => t.id), [1]);

      expect(vm.daftarTugas.map((t) => t.id), [1, 2, 3]);

      vm.setFilterMataKuliah(1);
      expect(vm.daftarTugas.map((t) => t.id), [1, 2]);
      expect(vm.totalTugas, 3);

      vm.setFilterMataKuliah(0);
      expect(vm.filterMataKuliahId, isNull);
      expect(vm.daftarTugas.length, 3);

      vm.setFilterStatus(FilterStatusTugas.lewatTenggat);
      expect(vm.daftarTugas.map((t) => t.id), [1]);

      vm.setFilterStatus(FilterStatusTugas.selesai);
      expect(vm.daftarTugas.map((t) => t.id), [3]);

      vm.setFilterStatus(FilterStatusTugas.belumSelesai);
      expect(vm.daftarTugas.map((t) => t.id), [1, 2]);

      vm.setKataKunciPencarian('provider');
      expect(vm.daftarTugas.map((t) => t.id), [1]);

      vm.setFilterStatus(FilterStatusTugas.semua);
      vm.setKataKunciPencarian('basis data');
      expect(vm.daftarTugas.map((t) => t.id), [3]);

      vm.setKataKunciPencarian('tidak ada');
      expect(vm.isKosong, isTrue);
      expect(vm.hasDataAsli, isTrue);
      expect(vm.hasFilterAktif, isTrue);

      vm.resetFilter();
      expect(vm.isBerhasil, isTrue);
      expect(vm.hasFilterAktif, isFalse);
      expect(vm.daftarTugas.length, 3);
    });

    test('CRUD tambah, ubah, toggle selesai, hapus, dan penanganan error', () async {
      final repo = _FakeTugasRepository();
      final vm = TugasViewModel(repository: repo, nowProvider: () => now);
      await vm.loadTugas();
      expect(vm.isKosong, isTrue);

      await vm.tambahTugas(
        Tugas(
          mataKuliahId: 1,
          judul: 'Tugas Baru',
          tenggat: DateTime(2026, 12, 12),
        ),
      );
      expect(vm.isBerhasil, isTrue);
      expect(vm.daftarTugas.length, 1);

      final tugasTersimpan = vm.daftarTugas.first;
      await vm.ubahTugas(tugasTersimpan.copyWith(judul: 'Tugas Diubah'));
      expect(vm.daftarTugas.first.judul, 'Tugas Diubah');

      await vm.toggleStatusSelesai(vm.daftarTugas.first);
      expect(vm.daftarTugas.first.isSelesai, isTrue);

      repo.writeError = Exception('Disk penuh');
      await expectLater(
        vm.tambahTugas(
          Tugas(
            mataKuliahId: 1,
            judul: 'Gagal',
            tenggat: DateTime(2026, 12, 14),
          ),
        ),
        throwsA(isA<Exception>()),
      );
      expect(vm.errorMessage, contains('Gagal menambahkan tugas'));
      expect(vm.daftarTugas.length, 1);
      expect(vm.isBerhasil, isTrue);

      repo.writeError = null;
      await expectLater(
        vm.ubahTugas(
          Tugas(
            mataKuliahId: 1,
            judul: 'Tanpa ID',
            tenggat: DateTime(2026, 12, 14),
          ),
        ),
        throwsA(isA<Exception>()),
      );

      await vm.hapusTugas(tugasTersimpan.id!);
      expect(vm.daftarTugas, isEmpty);
      expect(vm.isKosong, isTrue);
    });
  });

  group('TugasRepository SQLite', () {
    late Database db;
    late TugasRepository repository;

    setUp(() async {
      sqfliteFfiInit();
      db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onConfigure: (database) async {
            await database.execute('PRAGMA foreign_keys = ON');
          },
          onCreate: (database, version) async {
            await database.execute('''
              create table mata_kuliah (
                id integer primary key autoincrement,
                kode_mk text not null,
                nama_mk text not null,
                dosen text,
                sks integer default 2
              )
            ''');

            await database.execute('''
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
          },
        ),
      );

      await db.insert('mata_kuliah', {
        'id': 1,
        'kode_mk': 'IF101',
        'nama_mk': 'Pemrograman Mobile',
      });
      await db.insert('mata_kuliah', {
        'id': 2,
        'kode_mk': 'IF102',
        'nama_mk': 'Basis Data',
      });

      repository = TugasRepository(databaseProvider: () async => db);
    });

    tearDown(() async {
      await db.close();
    });

    test('insert, query, filter, update, toggle, dan delete tugas', () async {
      final id1 = await repository.insertTugas(
        Tugas(
          mataKuliahId: 1,
          judul: 'Tugas Selesai Lebih Awal',
          tenggat: DateTime(2026, 12, 10),
          isSelesai: true,
        ),
      );
      final id2 = await repository.insertTugas(
        Tugas(
          mataKuliahId: 1,
          judul: 'Tugas Belum Selesai B',
          tenggat: DateTime(2026, 12, 20),
        ),
      );
      final id3 = await repository.insertTugas(
        Tugas(
          mataKuliahId: 2,
          judul: 'Tugas Belum Selesai A',
          deskripsi: 'DDL SQLite',
          tenggat: DateTime(2026, 12, 12),
          prioritas: 'Tinggi',
        ),
      );

      final semua = await repository.getAllTugas();
      expect(semua.map((t) => t.id), [id3, id2, id1]);

      final byId = await repository.getTugasById(id3);
      expect(byId?.judul, 'Tugas Belum Selesai A');
      expect(byId?.prioritas, 'Tinggi');
      expect(await repository.getTugasById(9999), isNull);

      final byMk1 = await repository.getTugasByMataKuliah(1);
      expect(byMk1.map((t) => t.id), [id2, id1]);

      final selesai = await repository.getTugasByStatus(isSelesai: true);
      expect(selesai.map((t) => t.id), [id1]);

      final terfilter = await repository.getTugasTerfilter(
        mataKuliahId: 1,
        isSelesai: false,
      );
      expect(terfilter.map((t) => t.id), [id2]);

      await repository.updateTugas(
        byId!.copyWith(judul: 'Tugas Diubah', deskripsi: 'Updated'),
      );
      expect((await repository.getTugasById(id3))?.judul, 'Tugas Diubah');

      await repository.toggleStatusSelesai(id3, true);
      expect((await repository.getTugasById(id3))?.isSelesai, isTrue);

      await expectLater(
        repository.updateTugas(
          Tugas(
            mataKuliahId: 1,
            judul: 'Tanpa ID',
            tenggat: DateTime(2026, 12, 12),
          ),
        ),
        throwsArgumentError,
      );

      await repository.deleteTugas(id2);
      expect(await repository.getTugasById(id2), isNull);
    });
  });
}
