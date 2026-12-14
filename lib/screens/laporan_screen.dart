import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/grafik_bulanan.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);
  int? _minggu;

  void _geser(int langkah) => setState(() {
        _bulan = DateTime(_bulan.year, _bulan.month + langkah);
        _minggu = null;
      });

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final now = DateTime.now();
    final bulanSekarang = DateTime(now.year, now.month);
    final daftar = controller.transaksiBulan(_bulan);
    final total = Ringkasan.dari(daftar);

    return Column(
      children: [
        const KepalaHalaman(
          child: Text('Laporan Keuangan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filled(
                    onPressed: _bulan.isAfter(controller.bulanPertama)
                        ? () => _geser(-1)
                        : null,
                    tooltip: 'Bulan sebelumnya',
                    icon: const Icon(Icons.chevron_left),
                  ),
                  SizedBox(
                    width: 170,
                    child: Text(labelBulan(_bulan),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w700)),
                  ),
                  IconButton.filled(
                    onPressed: _bulan.isBefore(bulanSekarang)
                        ? () => _geser(1)
                        : null,
                    tooltip: 'Bulan berikutnya',
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GrafikBulanan(
                bulan: _bulan,
                minggu: controller.mingguan(_bulan),
                kosong: daftar.isEmpty,
                terpilih: _minggu,
                pilih: (i) =>
                    setState(() => _minggu = _minggu == i ? null : i),
              ),
              const SizedBox(height: 18),
              const Text('Ringkasan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _Baris('Total Uang Masuk', total.masuk, Warna.hijau),
              _Baris('Total Uang Keluar', total.keluar, Warna.merah),
              const Divider(color: Warna.garis, height: 20),
              _Baris(
                'Selisih',
                total.selisih,
                total.selisih < 0 ? Warna.merah : Warna.tinta,
                ukuran: 17,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.label, this.nilai, this.warna, {this.ukuran = 14.5});

  final String label;
  final int nilai;
  final Color warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13.5))),
          Text(rupiah(nilai),
              style: TextStyle(
                  fontSize: ukuran,
                  fontWeight: FontWeight.w700,
                  color: warna)),
        ],
      ),
    );
  }
}
