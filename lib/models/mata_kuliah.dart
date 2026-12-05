class MataKuliah {
  final int? id;
  final String kodeMk;
  final String namaMk;
  final String? dosen;
  final int sks;

  MataKuliah({
    this.id,
    required this.kodeMk,
    required this.namaMk,
    this.dosen,
    this.sks = 2,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_mk': kodeMk,
      'nama_mk': namaMk,
      'dosen': dosen,
      'sks': sks,
    };
  }

  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'],
      kodeMk: map['kode_mk'],
      namaMk: map['nama_mk'],
      dosen: map['dosen'],
      sks: map['sks'] ?? 2,
    );
  }
}