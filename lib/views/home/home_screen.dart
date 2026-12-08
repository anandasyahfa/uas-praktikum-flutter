import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../mata_kuliah/mata_kuliah_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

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
            icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Halaman Dashboard Tugas (Bagian Elga)\nGunakan ikon buku di kanan atas untuk Kelola Mata Kuliah.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}