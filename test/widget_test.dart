import 'package:flutter_test/flutter_test.dart';
import 'package:sakudu/utils/format.dart';

void main() {
  test('format rupiah', () {
    expect(rupiah(0), 'Rp 0');
    expect(rupiah(35000), 'Rp 35.000');
    expect(rupiah(4580000), 'Rp 4.580.000');
    expect(rupiah(-1500), '-Rp 1.500');
    expect(bacaJumlah('1.425.000'), 1425000);
    expect(bacaJumlah(''), 0);
  });

  test('label tanggal', () {
    final now = DateTime(2026, 11, 26, 7, 30);
    expect(labelHari(DateTime(2026, 11, 26), sekarang: now), 'Hari ini');
    expect(labelHari(DateTime(2026, 11, 25), sekarang: now), 'Kemarin');
    expect(labelHari(DateTime(2026, 11, 5), sekarang: now), '5 Nov');
    expect(labelHari(DateTime(2025, 12, 31), sekarang: now), '31 Des 2025');
  });

  test('sumbu grafik', () {
    expect(batasGrafik(0), 100000);
    expect(batasGrafik(3000000), 4000000);
    expect(batasGrafik(4000000), 4000000);
    expect(angkaSingkat(25000), '25 rb');
    expect(angkaSingkat(2500000), '2,5 jt');
  });
}
