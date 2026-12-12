import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uas_praktikum_flutter/models/mata_kuliah.dart';
import 'package:uas_praktikum_flutter/models/tugas.dart';
import 'package:uas_praktikum_flutter/views/tugas/form_tugas_screen.dart';

void main() {
  final mataKuliah = MataKuliah(id: 1, kodeMk: 'IF101', namaMk: 'Pemrograman');
  testWidgets('menampilkan validasi saat data wajib belum diisi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FormTugasScreen(
          daftarMataKuliah: [mataKuliah],
          onSimpan: (_) async {},
        ),
      ),
    );
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pump();
    expect(find.text('Judul tugas wajib diisi.'), findsOneWidget);
    expect(find.text('Mata kuliah wajib dipilih.'), findsOneWidget);
    expect(find.text('Tenggat wajib dipilih.'), findsOneWidget);
  });

  testWidgets('menyimpan perubahan tugas yang sudah ada', (
    WidgetTester tester,
  ) async {
    Tugas? savedTugas;
    final tugas = Tugas(
      id: 4,
      mataKuliahId: 1,
      judul: 'Judul lama',
      tenggat: DateTime(2026, 12, 20),
      isSelesai: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FormTugasScreen(
          daftarMataKuliah: [mataKuliah],
          tugas: tugas,
          onSimpan: (value) async {
            savedTugas = value;
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Judul baru');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(savedTugas?.id, 4);
    expect(savedTugas?.judul, 'Judul baru');
    expect(savedTugas?.isSelesai, isTrue);
  }); 

  testWidgets('menghapus tugas hanya setelah konfirmasi', (
    WidgetTester tester,
  ) async {
    var deletedId = 0;
    final tugas = Tugas(
      id: 7,
      mataKuliahId: 1,
      judul: 'Tugas percobaan',
      tenggat: DateTime(2026, 12, 20),
    );

    final form = FormTugasScreen(
      daftarMataKuliah: [mataKuliah],
      tugas: tugas,
      onSimpan: (_) async {},
      onHapus: (id) async {
        deletedId = id;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => form),
                );
              },
              child: const Text('Buka form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus tugas'));
    await tester.pumpAndSettle();
    expect(deletedId, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(deletedId, 7);
    expect(find.text('Tugas berhasil dihapus.'), findsOneWidget);
  });
}
