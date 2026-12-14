import 'dart:math';

const List<String> namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const List<String> namaBulanPendek = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// 1425000 -> "1.425.000"
String ribuan(int nilai) {
  final s = nilai.abs().toString();
  final hasil = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) hasil.write('.');
    hasil.write(s[i]);
  }
  return hasil.toString();
}

String rupiah(int nilai) => '${nilai < 0 ? '-' : ''}Rp ${ribuan(nilai)}';

/// Mengambil angka dari teks isian, misalnya "1.500.000" -> 1500000.
int bacaJumlah(String teks) =>
    int.tryParse(teks.replaceAll(RegExp(r'\D'), '')) ?? 0;

String _duaDigit(int n) => n.toString().padLeft(2, '0');

/// Format penyimpanan tanggal: yyyy-MM-dd (waktu lokal).
String kunciTanggal(DateTime d) =>
    '${d.year}-${_duaDigit(d.month)}-${_duaDigit(d.day)}';

String labelBulan(DateTime d) => '${namaBulan[d.month - 1]} ${d.year}';

String labelHari(DateTime tanggal, {DateTime? sekarang}) {
  final now = sekarang ?? DateTime.now();
  final kunci = kunciTanggal(tanggal);
  if (kunci == kunciTanggal(now)) return 'Hari ini';
  if (kunci == kunciTanggal(DateTime(now.year, now.month, now.day - 1))) {
    return 'Kemarin';
  }
  final tahun = tanggal.year == now.year ? '' : ' ${tanggal.year}';
  return '${tanggal.day} ${namaBulanPendek[tanggal.month - 1]}$tahun';
}

/// Batas atas sumbu grafik agar terbagi rata menjadi empat.
int batasGrafik(int nilaiTerbesar) {
  final kasar = max(nilaiTerbesar, 100000) / 4;
  final pangkat = pow(10, (log(kasar) / ln10).floor()).toDouble();
  const pengali = <double>[1, 2, 2.5, 5, 10];
  final langkah =
      pengali.map((k) => k * pangkat).firstWhere((s) => s >= kasar);
  return (langkah * 4).round();
}

String angkaSingkat(int nilai) {
  String rapikan(double v) {
    final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
    return s.replaceAll('.', ',');
  }

  if (nilai == 0) return '0';
  if (nilai >= 1000000000) return '${rapikan(nilai / 1000000000)} M';
  if (nilai >= 1000000) return '${rapikan(nilai / 1000000)} jt';
  return '${rapikan(nilai / 1000)} rb';
}
