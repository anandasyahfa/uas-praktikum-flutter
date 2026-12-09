import 'package:flutter/material.dart';
import '../../models/mata_kuliah.dart';
import '../../models/tugas.dart';

class FormTugasScreen extends StatefulWidget {
  const FormTugasScreen({
    super.key,
    required this.daftarMataKuliah,
    required this.onSimpan,
    this.tugas,
    this.onHapus,
  });

  final List<MataKuliah> daftarMataKuliah;
  final Tugas? tugas;
  final Future<void> Function(Tugas tugas) onSimpan;
  final Future<void> Function(int id)? onHapus;

  @override
  State<FormTugasScreen> createState() => _FormTugasScreenState();
}

class _FormTugasScreenState extends State<FormTugasScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;
  int? _mataKuliahId;
  DateTime? _tenggat;
  late String _prioritas;
  bool _isSubmitting = false;
  bool get _isEditing => widget.tugas != null;

  @override
  void initState() {
    super.initState();
    final tugas = widget.tugas;
    _judulController = TextEditingController(text: tugas?.judul ?? '');
    _deskripsiController = TextEditingController(text: tugas?.deskripsi ?? '');
    _mataKuliahId =
        widget.daftarMataKuliah.any(
          (mataKuliah) => mataKuliah.id == tugas?.mataKuliahId,
        )
        ? tugas?.mataKuliahId
        : null;
    _tenggat = tugas?.tenggat;
    _prioritas = tugas?.prioritas ?? 'Sedang';
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTenggat() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _tenggat ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _tenggat = selectedDate;
      });
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final tenggat = _tenggat;
    final mataKuliahId = _mataKuliahId;
    if (tenggat == null || mataKuliahId == null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final tugasLama = widget.tugas;
      await widget.onSimpan(
        Tugas(
          id: tugasLama?.id,
          mataKuliahId: mataKuliahId,
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim().isEmpty
              ? null
              : _deskripsiController.text.trim(),
          tenggat: tenggat,
          prioritas: _prioritas,
          isSelesai: tugasLama?.isSelesai ?? false,
        ),
      );

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Tugas berhasil diubah.'
                : 'Tugas berhasil ditambahkan.',
          ),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan tugas: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _konfirmasiHapus() async {
    final id = widget.tugas?.id;
    final onHapus = widget.onHapus;
    if (id == null || onHapus == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: const Text('Tugas ini akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await onHapus(id);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Tugas berhasil dihapus.')),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus tugas: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mataKuliahTersedia = widget.daftarMataKuliah
        .where((mataKuliah) => mataKuliah.id != null)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Tugas' : 'Tambah Tugas'),
        actions: [
          if (_isEditing && widget.onHapus != null)
            IconButton(
              tooltip: 'Hapus tugas',
              onPressed: _isSubmitting ? null : _konfirmasiHapus,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judulController,
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tugas wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (mataKuliahTersedia.isEmpty)
              const Text('Tambahkan mata kuliah terlebih dahulu.')
            else
              DropdownButtonFormField<int>(
                initialValue: _mataKuliahId,
                decoration: const InputDecoration(
                  labelText: 'Mata kuliah',
                  border: OutlineInputBorder(),
                ),
                items: mataKuliahTersedia
                    .map(
                      (mataKuliah) => DropdownMenuItem<int>(
                        value: mataKuliah.id,
                        child: Text(
                          '${mataKuliah.kodeMk} - ${mataKuliah.namaMk}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        setState(() {
                          _mataKuliahId = value;
                        });
                      },
                validator: (value) {
                  if (value == null) {
                    return 'Mata kuliah wajib dipilih.';
                  }
                  return null;
                },
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deskripsiController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (opsional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              minLines: 3,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isSubmitting ? null : _pilihTenggat,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _tenggat == null
                    ? 'Pilih tenggat'
                    : 'Tenggat: ${_formatTanggal(_tenggat!)}',
              ),
            ),
            if (_tenggat == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Tenggat wajib dipilih.',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _prioritas,
              decoration: const InputDecoration(
                labelText: 'Prioritas',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Rendah', child: Text('Rendah')),
                DropdownMenuItem(value: 'Sedang', child: Text('Sedang')),
                DropdownMenuItem(value: 'Tinggi', child: Text('Tinggi')),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _prioritas = value;
                        });
                      }
                    },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _simpan,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Tugas'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTanggal(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
