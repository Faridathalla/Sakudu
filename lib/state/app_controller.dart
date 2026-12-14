import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../models/target_tabungan.dart';
import '../models/transaksi.dart';

class Ringkasan {
  const Ringkasan(this.masuk, this.keluar);

  factory Ringkasan.dari(Iterable<Transaksi> daftar) {
    var masuk = 0;
    var keluar = 0;
    for (final t in daftar) {
      if (t.pemasukan) {
        masuk += t.jumlah;
      } else {
        keluar += t.jumlah;
      }
    }
    return Ringkasan(masuk, keluar);
  }

  final int masuk;
  final int keluar;
  int get selisih => masuk - keluar;
}

class Minggu {
  const Minggu(this.awal, this.akhir, this.ringkasan);
  final int awal;
  final int akhir;
  final Ringkasan ringkasan;
}

/// Menyimpan data yang sedang tampil. Semua perubahan ditulis ke SQLite
/// lebih dulu, lalu data dibaca ulang.
class AppController extends ChangeNotifier {
  AppController(this._db);

  final AppDatabase _db;

  bool memuat = true;
  Object? galat;
  List<Transaksi> transaksi = [];
  List<TargetTabungan> target = [];
  String nama = '';
  int saldoAwal = 0;

  int get totalSaldo => saldoAwal + Ringkasan.dari(transaksi).selisih;

  List<Transaksi> transaksiBulan(DateTime bulan) => transaksi
      .where((t) =>
          t.tanggal.year == bulan.year && t.tanggal.month == bulan.month)
      .toList();

  /// Empat kelompok: tanggal 1-7, 8-14, 15-21, dan 22 sampai akhir bulan.
  List<Minggu> mingguan(DateTime bulan) {
    final hariTerakhir = DateTime(bulan.year, bulan.month + 1, 0).day;
    final daftar = transaksiBulan(bulan);
    return List.generate(4, (i) {
      final awal = i * 7 + 1;
      final akhir = i == 3 ? hariTerakhir : awal + 6;
      return Minggu(
        awal,
        akhir,
        Ringkasan.dari(daftar.where(
            (t) => t.tanggal.day >= awal && t.tanggal.day <= akhir)),
      );
    });
  }

  /// Bulan paling lama yang bisa dibuka di laporan.
  DateTime get bulanPertama {
    final now = DateTime.now();
    var pertama = DateTime(now.year, now.month);
    for (final t in transaksi) {
      final bulan = DateTime(t.tanggal.year, t.tanggal.month);
      if (bulan.isBefore(pertama)) pertama = bulan;
    }
    return pertama;
  }

  Future<void> muat() async {
    memuat = true;
    galat = null;
    notifyListeners();
    try {
      await _bacaUlang();
    } catch (e) {
      galat = e;
    }
    memuat = false;
    notifyListeners();
  }

  Future<void> _bacaUlang() async {
    final daftarTransaksi = await _db.ambilTransaksi();
    final daftarTarget = await _db.ambilTarget();
    final pengaturan = await _db.ambilPengaturan();
    transaksi = daftarTransaksi;
    target = daftarTarget;
    nama = pengaturan['name'] ?? '';
    saldoAwal = int.tryParse(pengaturan['opening_balance'] ?? '') ?? 0;
  }

  Future<void> _segarkan() async {
    await _bacaUlang();
    notifyListeners();
  }

  Future<void> simpanTransaksi(Transaksi t) async {
    await _db.simpanTransaksi(t);
    await _segarkan();
  }

  Future<void> hapusTransaksi(Transaksi t) async {
    await _db.hapusTransaksi(t.id!);
    await _segarkan();
  }

  Future<void> simpanTarget(TargetTabungan t) async {
    await _db.simpanTarget(t);
    await _segarkan();
  }

  Future<void> hapusTarget(TargetTabungan t) async {
    await _db.hapusTarget(t.id!);
    await _segarkan();
  }

  Future<bool> setor(int idTarget, int jumlah) async {
    final berhasil = await _db.setor(idTarget, jumlah);
    await _segarkan();
    return berhasil;
  }

  Future<void> simpanProfil(String namaBaru, int saldoBaru) async {
    await _db.simpanProfil(namaBaru, saldoBaru);
    await _segarkan();
  }

  Future<void> kosongkan() async {
    await _db.kosongkan();
    await _segarkan();
  }
}
