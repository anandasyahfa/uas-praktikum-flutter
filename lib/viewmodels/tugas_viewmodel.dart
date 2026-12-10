import 'package:flutter/foundation.dart';
import '../models/tugas.dart';
import '../repositories/tugas_repository.dart';

enum TugasState {
  loading,
  kosong,
  berhasil,
  gagal,
}

enum FilterStatusTugas {
  semua('Semua'),
  belumSelesai('Belum Selesai'),
  selesai('Selesai'),
  lewatTenggat('Terlambat');

  const FilterStatusTugas(this.label);

  final String label;
}

class TugasViewModel extends ChangeNotifier {
  TugasViewModel({
    TugasRepository? repository,
    DateTime Function()? nowProvider,
  }) : _repository = repository ?? TugasRepository(),
       _nowProvider = nowProvider ?? DateTime.now;

  final TugasRepository _repository;
  final DateTime Function() _nowProvider;

  List<Tugas> _semuaTugas = [];
  TugasState _state = TugasState.kosong;
  String? _errorMessage;

  int? _filterMataKuliahId;
  FilterStatusTugas _filterStatus = FilterStatusTugas.semua;
  String _kataKunciPencarian = '';
  Map<int, String> _petaNamaMataKuliah = const {};

  TugasState get state => _state;
  bool get isLoading => _state == TugasState.loading;
  bool get isKosong => _state == TugasState.kosong;
  bool get isBerhasil => _state == TugasState.berhasil;
  bool get isGagal => _state == TugasState.gagal;
  String? get errorMessage => _errorMessage;

  int? get filterMataKuliahId => _filterMataKuliahId;
  FilterStatusTugas get filterStatus => _filterStatus;
  String get kataKunciPencarian => _kataKunciPencarian;
  bool get hasDataAsli => _semuaTugas.isNotEmpty;
  bool get hasFilterAktif =>
      _filterMataKuliahId != null ||
      _filterStatus != FilterStatusTugas.semua ||
      _kataKunciPencarian.trim().isNotEmpty;

  bool isTugasLewatTenggat(Tugas tugas) =>
      tugas.isLewatTenggatPada(_nowProvider());

  List<Tugas> get semuaTugas => List.unmodifiable(_semuaTugas);

  List<Tugas> get daftarTugasLewatTenggat =>
      List.unmodifiable(_semuaTugas.where(isTugasLewatTenggat));

  int get totalTugas => _semuaTugas.length;
  int get jumlahSelesai => _semuaTugas.where((t) => t.isSelesai).length;
  int get jumlahBelumSelesai => _semuaTugas.where((t) => !t.isSelesai).length;
  int get jumlahLewatTenggat =>
      _semuaTugas.where(isTugasLewatTenggat).length;

  List<Tugas> get daftarTugas {
    final kata = _kataKunciPencarian.trim().toLowerCase();

    final hasil = _semuaTugas.where((tugas) {
      if (_filterMataKuliahId != null &&
          tugas.mataKuliahId != _filterMataKuliahId) {
        return false;
      }

      final cocokStatus = switch (_filterStatus) {
        FilterStatusTugas.semua => true,
        FilterStatusTugas.belumSelesai => !tugas.isSelesai,
        FilterStatusTugas.selesai => tugas.isSelesai,
        FilterStatusTugas.lewatTenggat => isTugasLewatTenggat(tugas),
      };
      if (!cocokStatus) return false;

      if (kata.isNotEmpty) {
        final namaMk = _petaNamaMataKuliah[tugas.mataKuliahId] ?? '';
        final cocokJudul = tugas.judul.toLowerCase().contains(kata);
        final cocokDeskripsi =
            (tugas.deskripsi ?? '').toLowerCase().contains(kata);
        final cocokMk = namaMk.toLowerCase().contains(kata);
        if (!cocokJudul && !cocokDeskripsi && !cocokMk) {
          return false;
        }
      }

      return true;
    }).toList();

    hasil.sort((a, b) {
      if (a.isSelesai != b.isSelesai) {
        return a.isSelesai ? 1 : -1;
      }
      final aTerlambat = isTugasLewatTenggat(a);
      final bTerlambat = isTugasLewatTenggat(b);
      if (aTerlambat != bTerlambat) {
        return aTerlambat ? -1 : 1;
      }
      return a.tenggat.compareTo(b.tenggat);
    });

    return List.unmodifiable(hasil);
  }

  void setFilterMataKuliah(int? mataKuliahId) {
    _filterMataKuliahId =
        (mataKuliahId != null && mataKuliahId > 0) ? mataKuliahId : null;
    _terapkanPerubahanFilter();
  }

  void setFilterStatus(FilterStatusTugas status) {
    _filterStatus = status;
    _terapkanPerubahanFilter();
  }

  void setKataKunciPencarian(String kataKunci) {
    _kataKunciPencarian = kataKunci;
    _terapkanPerubahanFilter();
  }

  void setPetaNamaMataKuliah(Map<int, String> petaNama) {
    _petaNamaMataKuliah = Map.unmodifiable(petaNama);
    if (_kataKunciPencarian.trim().isNotEmpty &&
        _state != TugasState.loading &&
        _state != TugasState.gagal) {
      _perbaruiStateDariData();
    }
    notifyListeners();
  }

  void resetFilter() {
    _filterMataKuliahId = null;
    _filterStatus = FilterStatusTugas.semua;
    _kataKunciPencarian = '';
    _terapkanPerubahanFilter();
  }

  void _terapkanPerubahanFilter() {
    if (_state != TugasState.loading && _state != TugasState.gagal) {
      _perbaruiStateDariData();
    }
    notifyListeners();
  }

  void _perbaruiStateDariData() {
    _state = daftarTugas.isEmpty ? TugasState.kosong : TugasState.berhasil;
  }

  Future<void> loadTugas() async {
    _state = TugasState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _semuaTugas = await _repository.getAllTugas();
      _perbaruiStateDariData();
    } catch (e) {
      _errorMessage = 'Gagal memuat data tugas: $e';
      _state = TugasState.gagal;
    } finally {
      notifyListeners();
    }
  }

  Future<void> tambahTugas(Tugas tugas) => _jalankanMutasi(
    () => _repository.insertTugas(tugas),
    pesanGagal: 'Gagal menambahkan tugas',
  );

  Future<void> ubahTugas(Tugas tugas) => _jalankanMutasi(
    () async {
      if (tugas.id == null) {
        throw Exception('ID tugas tidak ditemukan.');
      }
      await _repository.updateTugas(tugas);
    },
    pesanGagal: 'Gagal memperbarui tugas',
  );

  Future<void> hapusTugas(int id) => _jalankanMutasi(
    () => _repository.deleteTugas(id),
    pesanGagal: 'Gagal menghapus tugas',
  );

  Future<void> toggleStatusSelesai(Tugas tugas) => _jalankanMutasi(
    () async {
      final id = tugas.id;
      if (id == null) {
        throw Exception('ID tugas tidak ditemukan.');
      }
      await _repository.toggleStatusSelesai(id, !tugas.isSelesai);
    },
    pesanGagal: 'Gagal mengubah status tugas',
  );

  Future<void> _jalankanMutasi(
    Future<void> Function() aksi, {
    required String pesanGagal,
  }) async {
    try {
      await aksi();
      _semuaTugas = await _repository.getAllTugas();
      _errorMessage = null;
      _perbaruiStateDariData();
      notifyListeners();
    } catch (e) {
      _errorMessage = '$pesanGagal: $e';
      notifyListeners();
      if (e is Exception) rethrow;
      throw Exception(e.toString());
    }
  }
}
