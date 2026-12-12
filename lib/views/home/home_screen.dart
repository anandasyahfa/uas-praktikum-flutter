import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../models/tugas.dart';
import '../mata_kuliah/mata_kuliah_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String pencarian = '';
  String filterStatus = 'Semua';
  int filterMatkul = 0;
  final GlobalKey _daftarTugasKey = GlobalKey();

  final daftarStatus = ['Semua', 'Belum Selesai', 'Selesai', 'Terlambat'];

  final mataKuliah = {
    1: 'Pendidikan Pancasila',
    2: 'Rekayasa Kebutuhan Perangkat Lunak',
    3: 'Pemrograman Web Lanjut',
    4: 'Praktikum Pemrograman Web Lanjut',
    5: 'Pemrograman Perangkat Bergerak',
    6: 'Praktikum Pemrograman Perangkat Bergerak',
    7: 'Basis Data Lanjut',
    8: 'Praktikum Basis Data Lanjut',
    9: 'Statistika',
    10: 'Metode dan Model Pengembangan Perangkat Lunak',
    11: 'Interoperabilitas',
    12: 'Praktikum Interoperabilitas',
  };

  final daftarTugas = [
    Tugas(
      mataKuliahId: 6,
      judul: 'Project UAS Flutter',
      tenggat: DateTime(2026, 12, 20, 23, 59),
    ),
    Tugas(
      mataKuliahId: 2,
      judul: 'Penyusunan Dokumen SRS',
      tenggat: DateTime(2026, 12, 9, 23, 59),
      isSelesai: true,
    ),
    Tugas(
      mataKuliahId: 8,
      judul: 'MySQL Function',
      tenggat: DateTime(2026, 12, 7, 23, 59),
    ),
    Tugas(
      mataKuliahId: 4,
      judul: 'Project Laravel',
      tenggat: DateTime(2026, 12, 15, 23, 59),
    ),
    Tugas(
      mataKuliahId: 9,
      judul: 'Analisis Data Statistik',
      tenggat: DateTime(2026, 12, 18, 23, 59),
    ),
    Tugas(
      mataKuliahId: 12,
      judul: 'Implementasi REST API',
      tenggat: DateTime(2026, 12, 8, 23, 59),
      isSelesai: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();

    final total = daftarTugas.length;
    final selesai = daftarTugas.where((t) => t.isSelesai).length;
    final terlambat = daftarTugas.where((t) => t.isLewatTenggat).length;
    final belumSelesai = total - selesai - terlambat;
    final kata = pencarian.trim().toLowerCase();

    final hasil = daftarTugas.where((t) {
      final namaMk = mataKuliah[t.mataKuliahId] ?? '';

      final cocokPencarian =
          t.judul.toLowerCase().contains(kata) ||
          namaMk.toLowerCase().contains(kata);

      bool cocokStatus = true;

      if (filterStatus == 'Selesai') {
        cocokStatus = t.isSelesai;
      } else if (filterStatus == 'Belum Selesai') {
        cocokStatus = !t.isSelesai && !t.isLewatTenggat;
      } else if (filterStatus == 'Terlambat') {
        cocokStatus = t.isLewatTenggat;
      }

      final cocokMatkul = filterMatkul == 0 || t.mataKuliahId == filterMatkul;

      return cocokPencarian && cocokStatus && cocokMatkul;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengelola Tugas Kuliah'),
        actions: [
          IconButton(
            tooltip: 'Kelola Mata Kuliah',
            icon: const Icon(Icons.book),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MataKuliahScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Ganti Tema',
            icon: Icon(tema.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => tema.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const Text('Ringkasan tugas kuliah kamu'),
                const SizedBox(height: 20),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 700
                        ? 4
                        : 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 130,
                  ),
                  children: [
                    kartuRingkasan(
                      'Total Tugas',
                      total,
                      Icons.assignment,
                      Colors.blue,
                      'Semua',
                    ),
                    kartuRingkasan(
                      'Belum Selesai',
                      belumSelesai,
                      Icons.access_time,
                      Colors.orange,
                      'Belum Selesai',
                    ),
                    kartuRingkasan(
                      'Selesai',
                      selesai,
                      Icons.check_circle,
                      Colors.green,
                      'Selesai',
                    ),
                    kartuRingkasan(
                      'Terlambat',
                      terlambat,
                      Icons.warning,
                      Colors.red,
                      'Terlambat',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari tugas kuliah...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      pencarian = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Filter Status',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: daftarStatus.map((status) {
                    return FilterChip(
                      label: Text(status),
                      selected: filterStatus == status,
                      onSelected: (dipilih) {
                        setState(() {
                          filterStatus = dipilih ? status : 'Semua';
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Filter Mata Kuliah',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Semua Mata Kuliah'),
                      selected: filterMatkul == 0,
                      onSelected: (dipilih) {
                        setState(() {
                          filterMatkul = 0;
                        });
                      },
                    ),
                    ...mataKuliah.entries.map((mk) {
                      return FilterChip(
                        label: Text(mk.value),
                        selected: filterMatkul == mk.key,
                        onSelected: (dipilih) {
                          setState(() {
                            filterMatkul = dipilih ? mk.key : 0;
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  key: _daftarTugasKey,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Tugas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('${hasil.length} tugas'),
                  ],
                ),
                const SizedBox(height: 12),
                if (hasil.isEmpty)
                  const Center(child: Text('Tugas tidak ditemukan'))
                else
                  ...hasil.map((tugas) => kartuTugas(tugas)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget kartuRingkasan(
    String judul,
    int jumlah,
    IconData icon,
    Color warna,
    String targetStatus,
  ) {
    return Card(
      color: warna.withValues(alpha: 0.12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          setState(() {
            filterStatus = targetStatus;
          });
          if (_daftarTugasKey.currentContext != null) {
         Scrollable.ensureVisible(
           _daftarTugasKey.currentContext!,
           duration: const Duration(milliseconds: 400),
           curve: Curves.easeInOut,
         );
       }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: warna, size: 28),
            Text(
              '$jumlah',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: warna,
              ),
            ),
            Text(judul, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget kartuTugas(Tugas tugas) {
    String status = 'Belum Selesai';
    Color warna = Colors.orange;

    if (tugas.isSelesai) {
      status = 'Selesai';
      warna = Colors.green;
    } else if (tugas.isLewatTenggat) {
      status = 'Terlambat';
      warna = Colors.red;
    }

    final namaMk = mataKuliah[tugas.mataKuliahId] ?? 'Tidak diketahui';
    final tanggal = tugas.tenggat;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tugas.judul,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(namaMk),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tenggat: ${tanggal.day}/${tanggal.month}/${tanggal.year}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: warna,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
