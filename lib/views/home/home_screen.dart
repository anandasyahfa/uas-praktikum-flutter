import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../models/mata_kuliah.dart';
import '../../models/tugas.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../viewmodels/tugas_viewmodel.dart';
import '../mata_kuliah/mata_kuliah_screen.dart';
import '../tugas/form_tugas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _daftarTugasKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      final mkVm = context.read<MataKuliahViewModel>();
      final tugasVm = context.read<TugasViewModel>();
      await mkVm.loadMataKuliah();
      _sinkronkanPetaMataKuliah(mkVm.daftarMataKuliah);
      await tugasVm.loadTugas();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _sinkronkanPetaMataKuliah(List<MataKuliah> listMk) {
    final peta = <int, String>{};
    for (final mk in listMk) {
      if (mk.id != null) {
        peta[mk.id!] = mk.namaMk;
      }
    }
    context.read<TugasViewModel>().setPetaNamaMataKuliah(peta);
  }

  Future<void> _bukaFormTugas(
    List<MataKuliah> listMk, {
    Tugas? tugasEdit,
  }) async {
    if (listMk.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tambahkan minimal 1 Mata Kuliah dulu lewat ikon buku di kanan atas.',
          ),
        ),
      );
      return;
    }

    final tugasVm = context.read<TugasViewModel>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormTugasScreen(
          daftarMataKuliah: listMk,
          tugas: tugasEdit,
          onSimpan: (tugasBaru) async {
            if (tugasEdit == null) {
              await tugasVm.tambahTugas(tugasBaru);
            } else {
              await tugasVm.ubahTugas(tugasBaru);
            }
          },
          onHapus: tugasEdit != null
              ? (id) async {
                  await tugasVm.hapusTugas(id);
                }
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    final mkVm = context.watch<MataKuliahViewModel>();
    final tugasVm = context.watch<TugasViewModel>();

    final listMk = mkVm.daftarMataKuliah;
    final petaMk = <int, String>{
      for (final mk in listMk)
        if (mk.id != null) mk.id!: mk.namaMk,
    };

    final total = tugasVm.totalTugas;
    final selesai = tugasVm.jumlahSelesai;
    final terlambat = tugasVm.jumlahLewatTenggat;
    final belumSelesai = total - selesai - terlambat;
    final hasil = tugasVm.daftarTugas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengelola Tugas Kuliah'),
        actions: [
          IconButton(
            tooltip: 'Kelola Mata Kuliah',
            icon: const Icon(Icons.book),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MataKuliahScreen()),
              );
              if (!mounted) return;
              await mkVm.loadMataKuliah();
              _sinkronkanPetaMataKuliah(mkVm.daftarMataKuliah);
              await tugasVm.loadTugas();
            },
          ),
          IconButton(
            tooltip: 'Ganti Tema',
            icon: Icon(tema.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => tema.toggleTheme(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormTugas(listMk),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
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
                    crossAxisCount:
                        MediaQuery.of(context).size.width > 700 ? 4 : 2,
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
                      FilterStatusTugas.semua,
                    ),
                    kartuRingkasan(
                      'Belum Selesai',
                      belumSelesai < 0 ? 0 : belumSelesai,
                      Icons.access_time,
                      Colors.orange,
                      FilterStatusTugas.belumSelesai,
                    ),
                    kartuRingkasan(
                      'Selesai',
                      selesai,
                      Icons.check_circle,
                      Colors.green,
                      FilterStatusTugas.selesai,
                    ),
                    kartuRingkasan(
                      'Terlambat',
                      terlambat,
                      Icons.warning,
                      Colors.red,
                      FilterStatusTugas.lewatTenggat,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari tugas kuliah...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: tugasVm.kataKunciPencarian.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              tugasVm.setKataKunciPencarian('');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) => tugasVm.setKataKunciPencarian(value),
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
                  children: FilterStatusTugas.values.map((status) {
                    return FilterChip(
                      label: Text(status.label),
                      selected: tugasVm.filterStatus == status,
                      onSelected: (dipilih) {
                        tugasVm.setFilterStatus(
                          dipilih ? status : FilterStatusTugas.semua,
                        );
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
                      selected: tugasVm.filterMataKuliahId == null,
                      onSelected: (_) => tugasVm.setFilterMataKuliah(null),
                    ),
                    ...listMk.where((mk) => mk.id != null).map((mk) {
                      return FilterChip(
                        label: Text(mk.namaMk),
                        selected: tugasVm.filterMataKuliahId == mk.id,
                        onSelected: (dipilih) {
                          tugasVm.setFilterMataKuliah(dipilih ? mk.id : null);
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
                if (tugasVm.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (hasil.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        tugasVm.hasDataAsli
                            ? 'Tugas tidak ditemukan sesuai filter'
                            : 'Belum ada tugas. Ketuk "+ Tambah Tugas" untuk mulai.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...hasil.map((tugas) => kartuTugas(tugas, petaMk, listMk)),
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
    FilterStatusTugas targetStatus,
  ) {
    return Card(
      color: warna.withValues(alpha: 0.12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.read<TugasViewModel>().setFilterStatus(targetStatus);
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

  Widget kartuTugas(
    Tugas tugas,
    Map<int, String> petaMk,
    List<MataKuliah> listMk,
  ) {
    final tugasVm = context.read<TugasViewModel>();
    String status = 'Belum Selesai';
    Color warna = Colors.orange;

    if (tugas.isSelesai) {
      status = 'Selesai';
      warna = Colors.green;
    } else if (tugasVm.isTugasLewatTenggat(tugas)) {
      status = 'Terlambat';
      warna = Colors.red;
    }

    final namaMk = petaMk[tugas.mataKuliahId] ?? 'Tidak diketahui';
    final tanggal = tugas.tenggat;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: tugas.isSelesai,
                  onChanged: (_) => tugasVm.toggleStatusSelesai(tugas),
                ),
                Expanded(
                  child: Text(
                    tugas.judul,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      decoration:
                          tugas.isSelesai ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Tugas',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _bukaFormTugas(listMk, tugasEdit: tugas),
                ),
                IconButton(
                  tooltip: 'Hapus Tugas',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    if (tugas.id != null) {
                      await tugasVm.hapusTugas(tugas.id!);
                    }
                  },
                ),
              ],
            ),
            Text(namaMk),
            if (tugas.deskripsi != null && tugas.deskripsi!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                tugas.deskripsi!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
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
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: warna,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('Prioritas: ${tugas.prioritas}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}