import 'package:flutter/foundation.dart';
import '../models/mata_kuliah.dart';
import '../repositories/mata_kuliah_repository.dart';

class MataKuliahViewModel extends ChangeNotifier {
  final MataKuliahRepository _repository = MataKuliahRepository();

  List<MataKuliah> _daftarMataKuliah = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MataKuliah> get daftarMataKuliah => _daftarMataKuliah;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMataKuliah() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _daftarMataKuliah = await _repository.getAllMataKuliah();
    } catch (e) {
      _errorMessage = 'Gagal memuat data mata kuliah: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> tambahMataKuliah(MataKuliah mk) async {
    await _repository.insertMataKuliah(mk);
    await loadMataKuliah();
  }

  Future<void> ubahMataKuliah(MataKuliah mk) async {
    await _repository.updateMataKuliah(mk);
    await loadMataKuliah();
  }

  Future<String?> hapusMataKuliah(int id) async {
    final sedangDipakai = await _repository.isMataKuliahDipakai(id);
    if (sedangDipakai) {
      return 'Mata kuliah tidak bisa dihapus karena masih memiliki daftar tugas.';
    }
    await _repository.deleteMataKuliah(id);
    await loadMataKuliah();
    return null;
  }
}