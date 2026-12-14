import 'package:flutter/material.dart';

import 'transaksi.dart';

class Kategori {
  const Kategori(this.kode, this.label, this.ikon);
  final String kode;
  final String label;
  final IconData ikon;
}

const List<Kategori> kategoriMasuk = [
  Kategori('gaji', 'Gaji & usaha', Icons.payments_outlined),
  Kategori('lain', 'Lainnya', Icons.more_horiz),
];

const List<Kategori> kategoriKeluar = [
  Kategori('belanja', 'Belanja', Icons.shopping_cart_outlined),
  Kategori('makan', 'Makan & minum', Icons.local_cafe_outlined),
  Kategori('transport', 'Transportasi', Icons.directions_bus_outlined),
  Kategori('rumah', 'Rumah & kos', Icons.home_outlined),
  Kategori('pulsa', 'Pulsa & internet', Icons.smartphone_outlined),
  Kategori('lain', 'Lainnya', Icons.more_horiz),
];

List<Kategori> daftarKategori(JenisTransaksi jenis) =>
    jenis == JenisTransaksi.masuk ? kategoriMasuk : kategoriKeluar;

IconData ikonKategori(String kode) {
  for (final k in [...kategoriMasuk, ...kategoriKeluar]) {
    if (k.kode == kode) return k.ikon;
  }
  return Icons.more_horiz;
}
