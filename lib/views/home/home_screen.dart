
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../mata_kuliah/mata_kuliah_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const daftarTugas = [
    {
      'judul': 'Project UAS Flutter',
      'matkul': 'Praktikum Pemrograman Perangkat Bergerak',
      'deadline': '20 Desember 2026',
      'status': 'Belum Selesai',
    },
    {
      'judul': 'Penyusunan Dokumen SRS',
      'matkul': 'Rekayasa Kebutuhan Perangkat Lunak',
      'deadline': '9 Desember 2026',
      'status': 'Selesai',
    },
    {
      'judul': 'MySQL Function',
      'matkul': 'Praktikum Basis Data Lanjut',
      'deadline': '7 Desember 2026',
      'status': 'Terlambat',
    },
    {
      'judul': 'Project Laravel',
      'matkul': 'Praktikum Pemrograman Web Lanjut',
      'deadline': '15 Desember 2026',
      'status': 'Belum Selesai',
    },
    {
      'judul': 'Analisis Data Statistik',
      'matkul': 'Statistika',
      'deadline': '18 Desember 2026',
      'status': 'Belum Selesai',
    },
    {
      'judul': 'Implementasi REST API',
      'matkul': 'Praktikum Interoperabilitas',
      'deadline': '8 Desember 2026',
      'status': 'Selesai',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final total = daftarTugas.length;
    final selesai = daftarTugas
        .where((t) => t['status'] == 'Selesai').length;
    final terlambat = daftarTugas
        .where((t) => t['status'] == 'Terlambat').length;
    final belumSelesai = total - selesai;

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
                MaterialPageRoute(
                  builder: (_) => const MataKuliahScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Ganti Tema',
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => themeProvider.toggleTheme(),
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
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Ringkasan tugas kuliah kamu'),
                const SizedBox(height: 20),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        MediaQuery.of(context).size.width > 700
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
                    ),
                    kartuRingkasan(
                      'Belum Selesai',
                      belumSelesai,
                      Icons.access_time,
                      Colors.orange,
                    ),
                    kartuRingkasan(
                      'Selesai',
                      selesai,
                      Icons.check_circle,
                      Colors.green,
                    ),
                    kartuRingkasan(
                      'Terlambat',
                      terlambat,
                      Icons.warning,
                      Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Daftar Tugas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...daftarTugas.map((tugas) => kartuTugas(tugas)),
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
  ) {
    return Card(
      color: warna.withValues(alpha: 0.12),
      elevation: 0,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: warna, size: 28),
          const SizedBox(height: 5),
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
    );
  }

  Widget kartuTugas(Map<String, String> tugas) {
    final status = tugas['status']!;

    Color warna = Colors.orange;

    if (status == 'Selesai') {
      warna = Colors.green;
    } else if (status == 'Terlambat') {
      warna = Colors.red;
    }

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tugas['judul']!,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(tugas['matkul']!),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('Tenggat: ${tugas['deadline']}'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: warna,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
