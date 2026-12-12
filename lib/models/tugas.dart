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

  bool get isLewatTenggat => isLewatTenggatPada(DateTime.now());

  // Tenggat tanpa jam (00:00:00 dari date picker) baru terlambat setelah harinya lewat.
  bool isLewatTenggatPada(DateTime referensi) {
    if (isSelesai) return false;

    final hanyaTanggal =
        tenggat.hour == 0 &&
        tenggat.minute == 0 &&
        tenggat.second == 0 &&
        tenggat.millisecond == 0 &&
        tenggat.microsecond == 0;

    if (hanyaTanggal) {
      final awalHariReferensi = DateTime(
        referensi.year,
        referensi.month,
        referensi.day,
      );
      return tenggat.isBefore(awalHariReferensi);
    }

    return tenggat.isBefore(referensi);
  }

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? judul,
    String? deskripsi,
    bool clearDeskripsi = false,
    DateTime? tenggat,
    String? prioritas,
    bool? isSelesai,
  }) {
    return Tugas(
      id: id ?? this.id,
      mataKuliahId: mataKuliahId ?? this.mataKuliahId,
      judul: judul ?? this.judul,
      deskripsi: clearDeskripsi ? null : (deskripsi ?? this.deskripsi),
      tenggat: tenggat ?? this.tenggat,
      prioritas: prioritas ?? this.prioritas,
      isSelesai: isSelesai ?? this.isSelesai,
    );
  }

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