# SAKUDU

Aplikasi pencatat keuangan dengan Flutter (Dart) dan SQLite (`sqflite`), untuk Android dan iOS.

> Kode ini belum pernah dikompilasi di sini. Build APK lewat GitHub Actions (lihat bawah).

## APK lewat GitHub

Push isi folder ini ke repo GitHub. Tab **Actions → Build APK** membuat `app-release.apk`
(unduh dari *Artifacts*). Push tag `v1.0.0` untuk membuat **Release** dengan APK terlampir.

## Menjalankan

Butuh Flutter 3.24 atau lebih baru. Buka terminal di folder `sakudu`, lalu jalankan berurutan:

```bash
# 1. Buat folder android/ dan ios/ (file yang sudah ada tidak ditimpa)
flutter create . --org com.sakudu --project-name sakudu --platforms android,ios

# 2. Unduh paket
flutter pub get

# 3. Pasang logo sebagai ikon aplikasi
dart run flutter_launcher_icons

# 4. Ubah nama di bawah ikon menjadi SAKUDU
dart run tool/atur_nama.dart

# 5. Periksa dan uji
flutter analyze
flutter test

# 6. Jalankan di emulator atau HP
flutter run
```

Membuat APK: `flutter build apk --release`. Hasilnya ada di
`build/app/outputs/flutter-apk/app-release.apk`. Untuk Play Store, atur dulu tanda
tangan rilis. iOS hanya bisa dibangun di macOS dengan Xcode.

Jangan pilih Chrome atau desktop Windows/Linux saat `flutter run`; `sqflite` tidak
mendukungnya tanpa tambahan.

Jika `flutter test` gagal karena pustaka SQLite tidak ditemukan di Linux, pasang
`libsqlite3-dev`.

## Susunan kode

| Folder | Isi |
|---|---|
| `lib/data/app_database.dart` | Skema dan semua perintah SQLite |
| `lib/state/` | Data yang tampil dan perhitungan |
| `lib/models/` | Transaksi, target, kategori |
| `lib/screens/` | Beranda, Semua Transaksi, Target, Laporan |
| `lib/sheets/` | Formulir tambah dan ubah |
| `lib/widgets/` | Komponen bersama dan grafik |
| `assets/` | Logo dan sumber ikon |

## Database (`sakudu.db`)

| Tabel | Kolom |
|---|---|
| `transactions` | id, type (`in`/`out`), amount, name, category, date, created_at |
| `goals` | id, name, target, saved, created_at |
| `settings` | key, value (`name`, `opening_balance`) |

Uang disimpan sebagai bilangan bulat rupiah. Jika skema diubah setelah aplikasi
dipakai, naikkan `AppDatabase.versi` dan tambahkan `onUpgrade`.

## Catatan

- Aplikasi mulai kosong: tidak ada data contoh. Atur nama dan saldo awal lewat profil.
- **Nabung** hanya menambah dana pada target; Total Saldo tidak berkurang.
- Data hanya ada di perangkat. Menghapus aplikasi bisa menghapus data; belum ada fitur cadangan.
