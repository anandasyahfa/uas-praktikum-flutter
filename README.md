# Pengelola Tugas Kuliah

Aplikasi ini membantu mencatat mata kuliah dan melihat ringkasan tugas kuliah. Data mata kuliah disimpan secara lokal dengan SQLite, sedangkan pilihan tema disimpan dengan SharedPreferences. Dashboard masih menampilkan data contoh yang ditulis langsung di kode. Fitur pengelolaan tugas belum tersambung ke dashboard.

## Menjalankan aplikasi

Buka terminal di folder proyek, lalu jalankan:

```bash
flutter pub get
flutter run -d chrome
```

Untuk menjalankannya sebagai aplikasi Windows:

```bash
flutter run -d windows
```

Jika muncul pesan tentang symlink saat menjalankan versi Windows, aktifkan **Developer Mode** di pengaturan Windows lalu coba lagi. Untuk melihat target yang tersedia, jalankan `flutter devices`.

## Menjalankan tes

```bash
flutter test
flutter analyze
```

Tes yang tersedia memeriksa model dan filter tugas, operasi penyimpanan tugas di SQLite sementara, serta validasi dan beberapa aksi pada form tugas.

## Arsitektur

```mermaid
flowchart TD
    Main[main.dart / MultiProvider]
    Theme[ThemeProvider]
    Home[HomeScreen]
    Demo[Data demo lokal di HomeScreen]
    MKView[MataKuliahScreen]
    MKVM[MataKuliahViewModel]
    MKRepo[MataKuliahRepository]
    TForm[FormTugasScreen]
    TVM[TugasViewModel]
    TRepo[TugasRepository]
    DB[DatabaseHelper]
    SQLite[(SQLite lokal)]
    Prefs[(SharedPreferences)]

    Main --> Theme
    Main --> MKVM
    Main --> TVM
    Main --> Home
    Theme --> Prefs
    Home --> Demo
    Home -->|navigasi kelola mata kuliah| MKView
    MKView --> MKVM --> MKRepo --> DB --> SQLite
    TVM --> TRepo --> DB
```

Pilihan tema disimpan oleh `ThemeProvider` melalui `SharedPreferences`. Saat ini, layar kelola mata kuliah sudah memakai SQLite. Sebaliknya, dashboard masih memakai data contoh dari `HomeScreen`. Kode untuk data tugas dan form-nya sudah ada, tetapi belum disambungkan ke layar utama.

## Skema tabel dan relasi

### `mata_kuliah`

| Kolom | Tipe | Aturan |
|---|---|---|
| `id` | INTEGER | Primary key, auto-increment |
| `kode_mk` | TEXT | Wajib diisi |
| `nama_mk` | TEXT | Wajib diisi |
| `dosen` | TEXT | Opsional |
| `sks` | INTEGER | Default `2` |

### `tugas`

| Kolom | Tipe | Aturan |
|---|---|---|
| `id` | INTEGER | Primary key, auto-increment |
| `mata_kuliah_id` | INTEGER | Wajib; foreign key ke `mata_kuliah.id` |
| `judul` | TEXT | Wajib diisi |
| `deskripsi` | TEXT | Opsional |
| `tenggat` | TEXT | Wajib; tanggal/waktu ISO 8601 |
| `prioritas` | TEXT | Wajib; pilihan form: Rendah, Sedang, atau Tinggi |
| `is_selesai` | INTEGER | Wajib; `0` belum selesai, `1` selesai; default `0` |

Satu mata kuliah bisa memiliki beberapa tugas, dan sebuah tugas harus terhubung ke satu mata kuliah (`mata_kuliah.id` → `tugas.mata_kuliah_id`). Karena relasi ini memakai `ON DELETE RESTRICT`, mata kuliah yang masih punya tugas tidak bisa dihapus.

## Demo dengan data fiktif

Untuk presentasi atau demo, gunakan contoh fiktif berikut:

| Data | Contoh |
|---|---|
| Mata kuliah | `IF301` — Rekayasa Aplikasi Bergerak; dosen: `Dr. Contoh`; 3 SKS |
| Tugas | `Rancangan prototipe kalender`; deskripsi: `Buat prototipe untuk data demo`; tenggat: `20/12/2026`; prioritas: Tinggi |

Nama dan tugas di atas hanya contoh, bukan data orang sungguhan. Data mata kuliah bisa dimasukkan lewat layar pengelolaannya. Form tugas belum tersambung ke dashboard, yang saat ini menampilkan daftar contoh dari kode aplikasi.

## Hasil pengujian

### Otomatis

| Perintah | Hasil |
|---|---|
| `flutter test` | 9 tes lulus |
| `flutter analyze` | Tidak ada masalah ditemukan |

### Manual (12 Desember 2026)

| Pemeriksaan | Hasil |
|---|---|
| Menjalankan `flutter run -d chrome` | Flutter tersambung ke Chrome dan tidak melaporkan runtime error. Namun, browser yang saya periksa hanya menampilkan halaman putih, jadi tampilan aplikasinya belum terverifikasi. |
| Menjalankan `flutter run -d windows` | Aplikasi belum berjalan. Windows meminta dukungan symlink; Developer Mode perlu diaktifkan. |
| Mencoba dashboard dan CRUD secara langsung | Belum sempat diuji langsung. Tes otomatis untuk form dan repository lulus, tetapi itu belum menggantikan pengecekan tampilan dan alur di aplikasi. |
