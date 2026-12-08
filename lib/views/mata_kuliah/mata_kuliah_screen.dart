import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/mata_kuliah.dart';
import '../../viewmodels/mata_kuliah_viewmodel.dart';

class MataKuliahScreen extends StatefulWidget {
  const MataKuliahScreen({super.key});

  @override
  State<MataKuliahScreen> createState() => _MataKuliahScreenState();
}

class _MataKuliahScreenState extends State<MataKuliahScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<MataKuliahViewModel>().loadMataKuliah();
      }
    });
  }

  void _tampilkanFormDialog({MataKuliah? mk}) {
    final formKey = GlobalKey<FormState>();
    final kodeController = TextEditingController(text: mk?.kodeMk ?? '');
    final namaController = TextEditingController(text: mk?.namaMk ?? '');
    final dosenController = TextEditingController(text: mk?.dosen ?? '');
    final sksController = TextEditingController(text: (mk?.sks ?? 2).toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(mk == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: kodeController,
                  decoration: const InputDecoration(labelText: 'Kode MK (mis. TIF301)'),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Kode MK wajib diisi' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Mata Kuliah'),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Nama MK wajib diisi' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: dosenController,
                  decoration: const InputDecoration(labelText: 'Nama Dosen (Opsional)'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: sksController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah SKS'),
                  validator: (val) {
                    final n = int.tryParse(val ?? '');
                    if (n == null || n < 1 || n > 6) return 'SKS harus antara 1 - 6';
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final vm = context.read<MataKuliahViewModel>();
              final dataBaru = MataKuliah(
                id: mk?.id,
                kodeMk: kodeController.text.trim(),
                namaMk: namaController.text.trim(),
                dosen: dosenController.text.trim().isEmpty ? null : dosenController.text.trim(),
                sks: int.parse(sksController.text.trim()),
              );

              if (mk == null) {
                await vm.tambahMataKuliah(dataBaru);
              } else {
                await vm.ubahMataKuliah(dataBaru);
              }

              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(mk == null ? 'Mata kuliah ditambahkan' : 'Mata kuliah diperbarui')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiHapus(MataKuliah mk) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text('Yakin ingin menghapus "${mk.namaMk}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && mounted) {
      final pesanError = await context.read<MataKuliahViewModel>().hapusMataKuliah(mk.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(pesanError ?? 'Mata kuliah berhasil dihapus'),
            backgroundColor: pesanError != null ? Colors.red : null,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Mata Kuliah')),
      body: Consumer<MataKuliahViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.errorMessage != null) {
            return Center(child: Text(vm.errorMessage!));
          }
          if (vm.daftarMataKuliah.isEmpty) {
            return const Center(
              child: Text('Belum ada mata kuliah.\nTekan tombol + untuk menambahkan.', textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: vm.daftarMataKuliah.length,
            itemBuilder: (context, index) {
              final mk = vm.daftarMataKuliah[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${mk.sks}')),
                  title: Text('${mk.kodeMk} - ${mk.namaMk}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(mk.dosen ?? 'Dosen belum diisi'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _tampilkanFormDialog(mk: mk),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _konfirmasiHapus(mk),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilkanFormDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}