import 'dart:math';

import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'common.dart';

/// Grafik batang pemasukan dan pengeluaran per minggu.
class GrafikBulanan extends StatelessWidget {
  const GrafikBulanan({
    super.key,
    required this.bulan,
    required this.minggu,
    required this.kosong,
    required this.terpilih,
    required this.pilih,
  });

  static const double _tinggi = 150;

  final DateTime bulan;
  final List<Minggu> minggu;
  final bool kosong;
  final int? terpilih;
  final ValueChanged<int> pilih;

  String get _keterangan {
    if (kosong) return 'Belum ada transaksi di bulan ini.';
    final i = terpilih;
    if (i == null) return 'Per minggu. Ketuk grafik untuk melihat angkanya.';
    final m = minggu[i];
    return '${m.awal}–${m.akhir} ${namaBulanPendek[bulan.month - 1]}\n'
        'Masuk ${rupiah(m.ringkasan.masuk)}, '
        'keluar ${rupiah(m.ringkasan.keluar)}';
  }

  @override
  Widget build(BuildContext context) {
    final terbesar = minggu.fold<int>(0,
        (a, m) => max(a, max(m.ringkasan.masuk, m.ringkasan.keluar)));
    final batas = batasGrafik(terbesar);

    return Kartu(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Analisis Bulanan',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Text(_keterangan,
                style: const TextStyle(fontSize: 12, color: Warna.redup)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: _tinggi,
            child: Row(
              children: [
                SizedBox(
                  width: 42,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i <= 4; i++)
                        Positioned(
                          right: 6,
                          bottom: _tinggi * i / 4 - 7,
                          child: Text(
                            angkaSingkat(batas * i ~/ 4),
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(
                                fontSize: 10.5, color: Warna.redup),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      for (var i = 0; i <= 4; i++)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: min(_tinggi * i / 4, _tinggi - 1),
                          child: const ColoredBox(
                            color: Warna.garis,
                            child: SizedBox(height: 1),
                          ),
                        ),
                      Positioned.fill(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < minggu.length; i++)
                              Expanded(child: _kelompok(i, batas)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 42),
            child: Row(
              children: [
                for (final m in minggu)
                  Expanded(
                    child: Text('${m.awal}–${m.akhir}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10.5, color: Warna.redup)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Wrap(
              spacing: 22,
              children: [
                _Legenda('Pemasukan', Warna.grafikMasuk),
                _Legenda('Pengeluaran', Warna.grafikKeluar),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kelompok(int i, int batas) {
    final m = minggu[i];
    Widget batang(int nilai, Color warna) => Container(
          width: 15,
          height: nilai == 0 ? 0.0 : max(3.0, _tinggi * nilai / batas),
          decoration: BoxDecoration(
            color: warna,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        );
    return Semantics(
      button: true,
      selected: terpilih == i,
      label: 'Tanggal ${m.awal} sampai ${m.akhir}: '
          'pemasukan ${rupiah(m.ringkasan.masuk)}, '
          'pengeluaran ${rupiah(m.ringkasan.keluar)}',
      excludeSemantics: true,
      onTap: () => pilih(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => pilih(i),
        child: ColoredBox(
          color: terpilih == i ? const Color(0x1F62675F) : Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              batang(m.ringkasan.masuk, Warna.grafikMasuk),
              const SizedBox(width: 3),
              batang(m.ringkasan.keluar, Warna.grafikKeluar),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda(this.label, this.warna);

  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
              color: warna, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12.5)),
      ],
    );
  }
}
