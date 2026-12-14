import 'package:flutter/material.dart';

class Warna {
  static const layar = Color(0xFFF1EFE7);
  static const kartu = Color(0xFFFFFFFF);
  static const tinta = Color(0xFF141714);
  static const redup = Color(0xFF62675F);
  static const garis = Color(0xFFE3E1D8);
  static const hijau = Color(0xFF23823A); // tombol, kontras cukup
  static const hijauLogo = Color(0xFF3BAA34);
  static const hijauMuda = Color(0xFFE1F0E0);
  static const kuningLogo = Color(0xFFEFC012);
  static const merah = Color(0xFFB92C2C);
  static const merahMuda = Color(0xFFF9E1DE);
  static const jalur = Color(0xFFE6E6E3);
  static const grafikMasuk = Color(0xFF23913F);
  static const grafikKeluar = Color(0xFFD4A000);
}

ThemeData temaSakudu() {
  final skema = ColorScheme.fromSeed(seedColor: Warna.hijau).copyWith(
    primary: Warna.hijau,
    onPrimary: Colors.white,
    surface: Warna.kartu,
    onSurface: Warna.tinta,
  );
  OutlineInputBorder tepi(Color warna, [double tebal = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: warna, width: tebal),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.layar,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Warna.layar,
      border: tepi(Warna.garis),
      enabledBorder: tepi(Warna.garis),
      focusedBorder: tepi(Warna.hijau, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}
