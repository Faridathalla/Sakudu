import 'package:flutter/material.dart';

import '../models/transaksi.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/baris_transaksi.dart';
import '../widgets/common.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  JenisTransaksi? _saring;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Transaksi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        backgroundColor: Warna.kartu,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final daftar = widget.controller.transaksi
              .where((t) => _saring == null || t.jenis == _saring)
              .toList();
          final isi = <Widget>[];
          String? hariTerakhir;
          for (final t in daftar) {
            final hari = kunciTanggal(t.tanggal);
            if (hari != hariTerakhir) {
              hariTerakhir = hari;
              isi.add(Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Text(labelHari(t.tanggal),
                    style: const TextStyle(
                        color: Warna.redup, fontWeight: FontWeight.w600)),
              ));
            }
            isi.add(BarisTransaksi(
              key: ValueKey(t.id),
              controller: widget.controller,
              transaksi: t,
            ));
          }

          const pilihan = <(String, JenisTransaksi?)>[
            ('Semua', null),
            ('Pemasukan', JenisTransaksi.masuk),
            ('Pengeluaran', JenisTransaksi.keluar),
          ];
          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (label, jenis) in pilihan)
                      ChoiceChip(
                        label: Text(label),
                        selected: _saring == jenis,
                        onSelected: (_) => setState(() => _saring = jenis),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (isi.isEmpty)
                  const KotakKosong('Belum ada transaksi di sini.')
                else
                  ...isi,
              ],
            ),
          );
        },
      ),
    );
  }
}
