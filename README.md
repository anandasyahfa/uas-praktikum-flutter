# Pengelola Tugas Kuliah

Aplikasi ini membantu mencatat mata kuliah dan melihat ringkasan tugas kuliah. Data mata kuliah disimpan secara lokal dengan SQLite, sedangkan pilihan tema disimpan dengan SharedPreferences. Dashboard masih menampilkan data contoh yang ditulis langsung di kode. Fitur pengelolaan tugas belum tersambung ke dashboard.

## Identitas & Daftar Anggota

- **Nama Produk:** Pengelola Tugas Kuliah
- **Pilihan Topik:** Pilihan B / Pengelolaan Tugas Kuliah
- **Kelas:** TRPL 2E / 2025
- **Program Studi:** Teknologi Rekayasa Perangkat Lunak — Politeknik Negeri Banyuwangi

| No  | Nama Lengkap                | NIM          | Kelas   | Kontribusi Spesifik                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| --- | --------------------------- | ------------ | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Ananda Syahfa Azzara        | 362558302008 | TRPL 2E | Setup struktur folder MVVM, konfigurasi `MultiProvider` & tema gelap/terang (`SharedPreferences`) di `main.dart`, skema `DatabaseHelper` SQLite (PK/FK `mata_kuliah` & `tugas`), implementasi CRUD penuh fitur **Kelola Mata Kuliah** (`MataKuliahRepository`, `MataKuliahViewModel`, `MataKuliahScreen`) beserta proteksi `ON DELETE RESTRICT`, integrasi `HomeScreen` agar terhubung penuh dengan SQLite & `FormTugasScreen`, perbaikan filter status `Belum Selesai` pada `TugasViewModel`, pengujian aplikasi di perangkat Android fisik, serta penyusunan `README.md`. |
| 2   | Guntur Afandi               | 362558302129 | TRPL 2E | Implementasi Model, `TugasRepository`, dan `TugasViewModel` menggunakan `Provider` (pengelolaan state _loading_, kosong, berhasil, gagal), serta logika filter tugas berdasarkan mata kuliah/status dan deteksi otomatis tugas melewati tenggat.                                                                                                                                                                                                                                                                                                                            |
| 3   | Elga Maulidia Akbari        | 362558302130 | TRPL 2E | Merancang antarmuka awal halaman utama (`HomeScreen`) meliputi tata letak kartu ringkasan jumlah tugas, tampilan daftar tugas dengan badge status tenggat, kolom pencarian (_search_), serta `FilterChip` status dan mata kuliah.                                                                                                                                                                                                                                                                                                                                           |
| 4   | Maulana Firdaus Adhipramana | 362558302011 | TRPL 2E | Implementasi halaman form tambah dan ubah tugas (`FormTugasScreen` lengkap dengan _date picker_ tenggat, dropdown mata kuliah, validasi input, dialog konfirmasi hapus, serta notifikasi `SnackBar`), serta pembuatan pengujian otomatis di folder `test/` (`flutter test`), serta penyusunan `README.md`.                                                                                                                                                                                                                                                                  |

````[cite: 19]

## Video demo

Video produk yang menjelaskan masalah pengguna dan menunjukkan aplikasi berjalan di HP:

[Tonton video demo di Google Drive](https://drive.google.com/file/d/1g_TFrt5PhstiEGw8UBTm_6j8H1K86y2D/view?usp=sharing)

Jika tautan tidak bisa dibuka, pastikan akses berkas diatur ke **Siapa saja yang memiliki link**.
## Prasyarat

- Flutter SDK terpasang (cek dengan `flutter doctor`).
- Untuk Windows: Developer Mode aktif.
- Untuk HP Android: kabel USB atau jaringan Wi-Fi yang sama dengan laptop.

## Menjalankan aplikasi

Buka terminal di folder proyek, lalu jalankan:

```bash
flutter pub get
flutter run -d chrome
````

Untuk menjalankannya sebagai aplikasi Windows:

```bash
flutter run -d windows
```

Jika muncul pesan tentang symlink saat menjalankan versi Windows, aktifkan **Developer Mode** di pengaturan Windows lalu coba lagi. Untuk melihat target yang tersedia, jalankan `flutter devices`.

## Menjalankan di HP

### Android lewat kabel USB (paling mudah)

1. Di HP, buka **Pengaturan → Tentang ponsel**, lalu ketuk **Nomor build** sebanyak 7 kali sampai Opsi pengembang aktif.
2. Buka **Pengaturan → Opsi pengembang**, lalu aktifkan **Debugging USB**.
3. Sambungkan HP ke laptop dengan kabel USB. Pilih **Izinkan** pada dialog "Izinkan debugging USB?" di HP.
4. Cek apakah HP terdeteksi:

   ```bash
   flutter devices
   ```

5. Jalankan aplikasi ke HP (ganti `<id-perangkat>` dengan ID dari langkah 4):

   ```bash
   flutter pub get
   flutter run -d <id-perangkat>
   ```

Jika HP tidak muncul, coba ganti kabel (pastikan kabel data, bukan kabel khusus charger), ubah mode USB ke **Transfer file**, atau pasang driver USB dari pabrikan HP. Jalankan `flutter doctor -v` untuk melihat masalah lainnya.

### Android lewat Wi-Fi (tanpa kabel)

Untuk Android 11 ke atas. Laptop dan HP harus di jaringan Wi-Fi yang sama.

1. Di **Opsi pengembang**, aktifkan **Debugging nirkabel**, lalu pilih **Pasangkan perangkat dengan kode pemasangan**.
2. Di laptop, jalankan perintah berikut dengan IP, port, dan kode yang tampil di HP:

   ```bash
   adb pair <ip>:<port-pairing>
   adb connect <ip>:<port-debugging>
   ```

3. Jalankan `flutter devices`, lalu `flutter run -d <id-perangkat>`.

### Memasang APK langsung ke HP

Cara ini berguna untuk demo, karena aplikasi tetap terpasang tanpa laptop.

```bash
flutter build apk --release
```

Berkas hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`. Pasang lewat USB:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Atau salin berkas APK ke HP (misalnya lewat kabel atau Google Drive), buka berkasnya, lalu izinkan pemasangan dari sumber tidak dikenal jika diminta.

### Emulator Android

```bash
flutter emulators
flutter emulators --launch <id-emulator>
flutter run
```

### Memeriksa penyimpanan lokal dan mode pesawat di HP

Aplikasi memakai SQLite dan SharedPreferences, jadi semua fitur yang sudah ada tidak butuh internet. Untuk membuktikannya:

1. Aktifkan **mode pesawat** di HP, lalu buka aplikasi.
2. Tambahkan atau ubah data mata kuliah.
3. Tutup paksa aplikasi: buka daftar aplikasi terbaru lalu geser aplikasi ke atas, atau **Pengaturan → Aplikasi → Pengelola Tugas Kuliah → Paksa berhenti**.
4. Buka aplikasi kembali. Data yang tadi disimpan seharusnya masih ada.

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

| Kolom     | Tipe    | Aturan                      |
| --------- | ------- | --------------------------- |
| `id`      | INTEGER | Primary key, auto-increment |
| `kode_mk` | TEXT    | Wajib diisi                 |
| `nama_mk` | TEXT    | Wajib diisi                 |
| `dosen`   | TEXT    | Opsional                    |
| `sks`     | INTEGER | Default `2`                 |

### `tugas`

| Kolom            | Tipe    | Aturan                                             |
| ---------------- | ------- | -------------------------------------------------- |
| `id`             | INTEGER | Primary key, auto-increment                        |
| `mata_kuliah_id` | INTEGER | Wajib; foreign key ke `mata_kuliah.id`             |
| `judul`          | TEXT    | Wajib diisi                                        |
| `deskripsi`      | TEXT    | Opsional                                           |
| `tenggat`        | TEXT    | Wajib; tanggal/waktu ISO 8601                      |
| `prioritas`      | TEXT    | Wajib; pilihan form: Rendah, Sedang, atau Tinggi   |
| `is_selesai`     | INTEGER | Wajib; `0` belum selesai, `1` selesai; default `0` |

Satu mata kuliah bisa memiliki beberapa tugas, dan sebuah tugas harus terhubung ke satu mata kuliah (`mata_kuliah.id` → `tugas.mata_kuliah_id`). Karena relasi ini memakai `ON DELETE RESTRICT`, mata kuliah yang masih punya tugas tidak bisa dihapus.

## Demo dengan data fiktif

Untuk presentasi atau demo, gunakan contoh fiktif berikut:

| Data        | Contoh                                                                                                                |
| ----------- | --------------------------------------------------------------------------------------------------------------------- |
| Mata kuliah | `IF301` — Rekayasa Aplikasi Bergerak; dosen: `Dr. Contoh`; 3 SKS                                                      |
| Tugas       | `Rancangan prototipe kalender`; deskripsi: `Buat prototipe untuk data demo`; tenggat: `20/12/2026`; prioritas: Tinggi |

Nama dan tugas di atas hanya contoh, bukan data orang sungguhan. Data mata kuliah bisa dimasukkan lewat layar pengelolaannya. Form tugas belum tersambung ke dashboard, yang saat ini menampilkan daftar contoh dari kode aplikasi.

### Urutan demo

1. Aktifkan mode pesawat di HP, lalu buka aplikasi.
2. Tambah mata kuliah `IF301` (data fiktif di atas).
3. Lihat daftar mata kuliah, lalu ubah nilai SKS atau nama dosen.
4. Tunjukkan aturan khusus: mata kuliah yang masih punya tugas tidak bisa dihapus (`ON DELETE RESTRICT`).
5. Hapus data mata kuliah yang tidak punya tugas.
6. Tutup paksa aplikasi, buka lagi, lalu tunjukkan bahwa data masih tersimpan.

## Hasil pengujian

### Otomatis

| Perintah          | Hasil                       |
| ----------------- | --------------------------- |
| `flutter test`    | 9 tes lulus                 |
| `flutter analyze` | Tidak ada masalah ditemukan |

### Manual di komputer (12 Desember 2026)

| Pemeriksaan                          | Hasil                                                                                                                                                                          |
| ------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Menjalankan `flutter run -d chrome`  | Flutter tersambung ke Chrome dan tidak melaporkan runtime error. Namun, browser yang diperiksa hanya menampilkan halaman putih, jadi tampilan aplikasinya belum terverifikasi. |
| Menjalankan `flutter run -d windows` | Aplikasi belum berjalan. Windows meminta dukungan symlink; Developer Mode perlu diaktifkan.                                                                                    |

#### Lingkungan uji

| Item             | Keterangan                                       |
| ---------------- | ------------------------------------------------ |
| Perangkat        | HP Android (isi model dan versi Android)         |
| Cara menjalankan | `flutter run` atau APK (isi sesuai yang dipakai) |
| Tanggal uji      | 12 Desember 2026                                 |
| Orientasi        | Potret                                           |

#### Ringkasan hasil

| No  | Pemeriksaan                                                                | Hasil                                                       |
| --- | -------------------------------------------------------------------------- | ----------------------------------------------------------- |
| 1   | Aplikasi terbuka dan dashboard tampil                                      | Berhasil                                                    |
| 2   | Tambah mata kuliah                                                         | Berhasil                                                    |
| 3   | Lihat daftar mata kuliah                                                   | Berhasil                                                    |
| 4   | Ubah mata kuliah                                                           | Berhasil                                                    |
| 5   | Hapus mata kuliah dengan dialog konfirmasi                                 | Berhasil                                                    |
| 6   | Mata kuliah yang masih punya tugas tidak bisa dihapus                      | Belum diuji (tugas dihapus lebih dulu)                      |
| 7   | Tambah tugas                                                               | Berhasil                                                    |
| 8   | Validasi tenggat wajib diisi                                               | Berhasil                                                    |
| 9   | Lihat daftar tugas                                                         | Berhasil                                                    |
| 10  | Tandai tugas selesai lewat kotak centang                                   | Berhasil                                                    |
| 11  | Ubah tugas lewat ikon pensil                                               | Berhasil                                                    |
| 12  | Hapus tugas                                                                | Berhasil                                                    |
| 13  | Aturan khusus: label **Terlambat** otomatis untuk tenggat yang sudah lewat | Berhasil                                                    |
| 14  | Aturan khusus: tugas tidak bisa dibuat tanpa minimal satu mata kuliah      | Berhasil                                                    |
| 15  | Angka ringkasan dashboard (total, belum selesai, selesai, terlambat)       | Berhasil                                                    |
| 16  | Filter status (Terlambat, Belum Selesai, Selesai)                          | Berhasil                                                    |
| 17  | Pencarian tugas dan filter mata kuliah                                     | Belum diuji (tidak ada di video)                            |
| 18  | Aplikasi berjalan dalam mode pesawat                                       | Belum diuji (ikon Wi-Fi dan sinyal masih terlihat di video) |
| 19  | Data tetap ada setelah aplikasi ditutup paksa dan dibuka lagi              | Belum diuji (tidak ada di video)                            |
| 20  | Tema gelap dan terang bertahan setelah aplikasi dibuka ulang               | Belum diuji                                                 |

#### Bukti Dokumentasi Pengujian

| Bukti                                                                                                      | Penjelasan                                                                                                                                                     |
| ---------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| <img src="bukti/01-dashboard-awal.jpg" alt="Dashboard awal" width="140">                                   | Dashboard tampil saat aplikasi pertama dibuka dengan semua angka statistik `0` karena belum ada tugas.                                                         |
| <img src="bukti/02-form-tambah-mata-kuliah.jpg" alt="Form tambah mata kuliah" width="140">                 | Dialog **Tambah Mata Kuliah** diisi dengan kode `TIF303` dan nama `MPPL`.                                                                                      |
| <img src="bukti/03-mata-kuliah-tersimpan.jpg" alt="Mata kuliah tersimpan" width="140">                     | Muncul pesan "Mata kuliah ditambahkan" dan daftar menampilkan 3 mata kuliah yang tersimpan.                                                                    |
| <img src="bukti/04-validasi-tenggat.jpg" alt="Validasi tenggat" width="140">                               | Form tugas dibuka dan pesan validasi "Tenggat wajib dipilih." tampil selama tanggal tenggat belum diisi.                                                       |
| <img src="bukti/05-pilih-tenggat.jpg" alt="Pemilih tanggal" width="140">                                   | Pemilih tanggal (_date picker_) terbuka dan tanggal tenggat berhasil dipilih.                                                                                  |
| <img src="bukti/06-tugas-tersimpan.jpg" alt="Tugas tersimpan" width="140">                                 | Muncul pesan "Tugas berhasil ditambahkan." dan tugas `rivew paper` masuk daftar dengan status Belum Selesai.                                                   |
| <img src="bukti/07-tugas-terlambat-dan-selesai.jpg" alt="Tugas terlambat dan selesai" width="140">         | Tugas `moke up web lanjut` yang melewati batas waktu berlabel **Terlambat**, sedangkan `rivew paper` tercentang dan judulnya dicoret dengan label **Selesai**. |
| <img src="bukti/08-ringkasan-dashboard.jpg" alt="Ringkasan dashboard" width="140">                         | Setelah 3 tugas tersimpan, kartu ringkasan menampilkan Total Tugas `3`, Belum Selesai `1`, Selesai `1`, dan Terlambat `1`.                                     |
| <img src="bukti/09-filter-terlambat.jpg" alt="Filter terlambat" width="140">                               | Filter status **Terlambat** diaktifkan sehingga daftar hanya menampilkan 1 tugas yang terlambat.                                                               |
| <img src="bukti/10-filter-belum-selesai.jpg" alt="Filter belum selesai" width="140">                       | Filter status **Belum Selesai** diaktifkan sehingga daftar hanya menampilkan tugas yang belum selesai dan belum lewat tenggat.                                 |
| <img src="bukti/11-daftar-tugas-kosong.jpg" alt="Daftar tugas kosong" width="140">                         | Seluruh tugas dihapus sehingga jumlah tugas turun dari 3 menjadi 0 dan muncul teks "Belum ada tugas. Ketuk '+ Tambah Tugas' untuk mulai."                      |
| <img src="bukti/12-konfirmasi-hapus-mata-kuliah.jpg" alt="Konfirmasi hapus mata kuliah" width="140">       | Dialog konfirmasi "Hapus Mata Kuliah?" muncul sebelum data dihapus, lalu muncul pesan "Mata kuliah berhasil dihapus".                                          |
| <img src="bukti/13-aturan-minimal-satu-mata-kuliah.jpg" alt="Aturan minimal satu mata kuliah" width="140"> | Ketika tombol tambah tugas ditekan saat daftar mata kuliah kosong, muncul pesan "Tambahkan minimal 1 Mata Kuliah dulu lewat ikon buku di kanan atas."          |
