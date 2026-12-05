class Tugas {
  final int? id;
  final int mataKuliahId;
  final String judul;
  final String? deskripsi;
  final DateTime tenggat;
  final String prioritas;
  final bool isSelesai;

  Tugas({
    this.id,
    required this.mataKuliahId,
    required this.judul,
    this.deskripsi,
    required this.tenggat,
    this.prioritas = 'Sedang',
    this.isSelesai = false,
  });

  bool get isLewatTenggat => !isSelesai && tenggat.isBefore(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mata_kuliah_id': mataKuliahId,
      'judul': judul,
      'deskripsi': deskripsi,
      'tenggat': tenggat.toIso8601String(),
      'prioritas': prioritas,
      'is_selesai': isSelesai ? 1 : 0,
    };
  }

  factory Tugas.fromMap(Map<String, dynamic> map) {
    return Tugas(
      id: map['id'],
      mataKuliahId: map['mata_kuliah_id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      tenggat: DateTime.parse(map['tenggat']),
      prioritas: map['prioritas'] ?? 'Sedang',
      isSelesai: (map['is_selesai'] ?? 0) == 1,
    );
  }
}