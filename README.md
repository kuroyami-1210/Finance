# Keuangan Saya

Aplikasi pencatat keuangan pribadi untuk Android yang bekerja sepenuhnya offline.
Semua data disimpan secara lokal di perangkat menggunakan SQLite (Drift).

## Fitur

- **Saldo Cash dan Saldo** tampil dalam dua kartu sejajar di Beranda.
- **Transaksi** pemasukan/pengeluaran dapat diarahkan ke Cash atau Saldo. Tarik Tunai memindahkan Saldo ke Cash; Top Up memindahkan Cash ke Saldo. Keduanya mendukung biaya admin yang dipotong dari dompet sumber dan dihitung sebagai pengeluaran.
- **Edit/hapus transaksi** tersedia selama 10 menit sejak transaksi dicatat.
- **Beranda**: dua kartu dompet, ringkasan bulan ini, transaksi terbaru, dan kartu menuju rekap bulanan.
- **Riwayat**: transaksi dikelompokkan per tanggal dengan filter bulan, jenis, dan kategori.
- **Rekap Bulanan**: total pemasukan, pengeluaran, selisih, perbandingan dengan bulan sebelumnya, serta rincian per kategori.
- **Rekap Grafik**: tren bulanan (3/6/12 bulan), komposisi kategori (donat interaktif), dan arus kas harian.
- **Pengaturan**: pilih Bahasa Indonesia atau English, tema dari 8 warna atau warna kustom, serta kelola kategori. Pemilih ikon kategori menampilkan ikon saja dan mencakup opsi transfer, top up, bank, dompet digital, QRIS, dan lainnya.
- 12 kategori bawaan (8 pengeluaran dan 4 pemasukan) sudah tersedia saat pertama kali digunakan.

## Menjalankan

### Android (target utama)

```bash
flutter pub get
flutter run -d android
```

Pastikan Android SDK sudah terpasang (via Android Studio) dan emulator atau HP Android dengan USB debugging sudah terdeteksi oleh `flutter devices`.

### Windows (pratinjau desktop)

Proyek ini sudah memiliki platform Windows di folder `windows/`. Sebelum menjalankan, siapkan:

1. **Visual Studio 2022** dengan workload **Desktop development with C++** (termasuk MSVC, Windows SDK, dan CMake). Setelah itu `flutter doctor` harus menampilkan tanda centang untuk Visual Studio.
2. **Developer Mode** Windows aktif (Settings → System → For developers → Development mode), karena build plugin Flutter di Windows membutuhkan dukungan symlink.

Lalu jalankan:

```bash
flutter run -d windows
```

Database lokal tersimpan sebagai `finance.sqlite` di folder dokumen pengguna Windows. Untuk build rilis: `flutter build windows`.

Jika skema database diubah, hasilkan ulang kode Drift:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Build APK lewat GitHub Actions

Workflow `.github/workflows/build-apk.yml` membangun APK bertanda tangan tetap di
cloud setiap kali kode di-push ke branch `main` (atau dipicu manual dari tab **Actions**).

Sebelum build pertama dengan penandatanganan tetap, tambahkan repository secrets berikut
di GitHub → **Settings → Secrets and variables → Actions → New repository secret**:

- `KEYSTORE_BASE64`
- `KEYSTORE_PASSWORD`
- `KEY_ALIAS`
- `KEY_PASSWORD`

Jangan commit keystore atau membagikan nilai secret. Setelah keystore stabil aktif,
pertahankan semua secret untuk build mendatang agar Android menerima APK baru sebagai
pembaruan aplikasi yang sama.

Build menghasilkan artifact **keuangan-saya-apk** berisi `app-release.apk`. Unduh zip
dari tab **Actions → workflow run → Artifacts**, ekstrak, lalu pasang APK di HP Android.

## Pengujian

```bash
flutter analyze
flutter test
```

- `test/finance_calculations_test.dart`: perhitungan saldo, rekap bulanan, perbandingan, tren, arus kas harian, filter, dan pengelompokan.
- `test/formatters_test.dart`: format rupiah, persentase, tanggal Indonesia, dan input nominal.
- `test/finance_repository_test.dart`: seed kategori, CRUD transaksi dan kategori, serta foreign key pada database Drift in-memory.
- `test/widget_test.dart`: alur utama UI (tambah/edit/hapus transaksi, filter riwayat, rekap bulanan & grafik, pengaturan, dan empty state).
