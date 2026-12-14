import 'package:flutter_test/flutter_test.dart';
import 'package:sakudu/data/app_database.dart';
import 'package:sakudu/models/target_tabungan.dart';
import 'package:sakudu/models/transaksi.dart';
import 'package:sakudu/state/app_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Transaksi _trx(JenisTransaksi jenis, int jumlah, String nama, DateTime tanggal,
        int urut) =>
    Transaksi(
      jenis: jenis,
      jumlah: jumlah,
      nama: nama,
      kategori: 'belanja',
      tanggal: tanggal,
      dibuatPada: urut,
    );

void main() {
  sqfliteFfiInit();

  late AppDatabase db;
  late AppController app;

  setUp(() async {
    db = AppDatabase(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    app = AppController(db);
    await app.muat();
  });

  tearDown(() => db.tutup());

  test('database baru kosong, tanpa data contoh', () {
    expect(app.galat, isNull);
    expect(app.transaksi, isEmpty);
    expect(app.target, isEmpty);
    expect(app.nama, '');
    expect(app.totalSaldo, 0);
  });

  test('jumlah per minggu sama dengan total bulan', () async {
    const masuk = JenisTransaksi.masuk;
    const keluar = JenisTransaksi.keluar;
    await app.simpanTransaksi(_trx(masuk, 200000, 'a', DateTime(2026, 11, 5), 1));
    await app.simpanTransaksi(_trx(keluar, 650000, 'b', DateTime(2026, 11, 2), 2));
    await app.simpanTransaksi(_trx(keluar, 150000, 'c', DateTime(2026, 11, 10), 3));
    await app.simpanTransaksi(_trx(masuk, 3000000, 'd', DateTime(2026, 11, 30), 4));

    final minggu = app.mingguan(DateTime(2026, 11));
    expect(minggu.map((m) => m.ringkasan.masuk), [200000, 0, 0, 3000000]);
    expect(minggu.map((m) => m.ringkasan.keluar), [650000, 150000, 0, 0]);
    expect(minggu.last.akhir, 30);
  });

  test('tambah, hapus, lalu pulihkan transaksi', () async {
    await app.simpanProfil('Budi', 1000000);
    await app.simpanTransaksi(_trx(
        JenisTransaksi.keluar, 80000, "Buku 'Dart'", DateTime(2026, 11, 26), 100));
    expect(app.totalSaldo, 920000);

    final baru = app.transaksi.first;
    await app.hapusTransaksi(baru);
    expect(app.totalSaldo, 1000000);

    await app.simpanTransaksi(baru);
    expect(app.totalSaldo, 920000);
    expect(app.transaksi.first.id, baru.id);
  });

  test('setoran tidak boleh melebihi target', () async {
    await app.simpanTarget(const TargetTabungan(
        nama: 'Laptop', target: 8000000, terkumpul: 4000000, dibuatPada: 1));
    final id = app.target.first.id!;
    expect(await app.setor(id, 500000), isTrue);
    expect(app.target.first.terkumpul, 4500000);
    expect(await app.setor(id, 9000000), isFalse);
    expect(await app.setor(id, 0), isFalse);
    expect(app.target.first.terkumpul, 4500000);
    expect(app.totalSaldo, 0);
  });

  test('hapus semua data', () async {
    await app.simpanTransaksi(
        _trx(JenisTransaksi.masuk, 5000, 'x', DateTime(2026, 11, 1), 1));
    await app.simpanTarget(const TargetTabungan(
        nama: 'T', target: 100, terkumpul: 0, dibuatPada: 1));
    await app.simpanProfil('Budi', 1000000);

    await app.kosongkan();
    expect(app.transaksi, isEmpty);
    expect(app.target, isEmpty);
    expect(app.totalSaldo, 0);
    expect(app.nama, 'Budi');
  });
}
