import 'package:flutter/material.dart';

import '../sheets/sheet_profil.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/baris_transaksi.dart';
import '../widgets/common.dart';
import 'transaksi_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final bulanIni =
        Ringkasan.dari(controller.transaksiBulan(DateTime.now()));
    final terakhir = controller.transaksi.take(3).toList();

    return Column(
      children: [
        KepalaHalaman(child: _Kepala(controller: controller)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
            children: [
              _KartuSaldo(
                saldo: controller.totalSaldo,
                masuk: bulanIni.masuk,
                keluar: bulanIni.keluar,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text('Transaksi Terakhir',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  if (terakhir.isNotEmpty)
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TransaksiScreen(controller: controller),
                        ),
                      ),
                      child: const Text('Lihat Semua'),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              if (terakhir.isEmpty)
                const KotakKosong(
                    'Belum ada transaksi. Tekan tombol + untuk mencatat '
                    'yang pertama.')
              else
                for (final t in terakhir)
                  BarisTransaksi(controller: controller, transaksi: t),
            ],
          ),
        ),
      ],
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          label: 'SAKUDU',
          image: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo_mark.png', height: 34),
              const SizedBox(width: 7),
              Image.asset('assets/images/logo_wordmark.png', height: 22),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => bukaSheetProfil(context, controller),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Halo,', style: TextStyle(fontSize: 12.5)),
                      Text(
                        '${controller.nama.isEmpty ? 'Kamu' : controller.nama}!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: Warna.hijauMuda,
                  child: Icon(Icons.person, color: Warna.hijau),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KartuSaldo extends StatelessWidget {
  const _KartuSaldo({
    required this.saldo,
    required this.masuk,
    required this.keluar,
  });

  final int saldo;
  final int masuk;
  final int keluar;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 22, 14, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                colors: [Color(0xFF1D7F38), Color(0xFF58A834)],
              ),
            ),
            child: Column(
              children: [
                const Text('Total Saldo',
                    style: TextStyle(color: Colors.white, fontSize: 14)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rupiah(saldo),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Arus('Pemasukan:', masuk, Icons.arrow_upward,
                        Warna.hijau),
                  ),
                  const VerticalDivider(width: 1, color: Warna.garis),
                  Expanded(
                    child: _Arus('Pengeluaran:', keluar, Icons.arrow_downward,
                        Warna.merah),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Arus extends StatelessWidget {
  const _Arus(this.label, this.nilai, this.ikon, this.warna);

  final String label;
  final int nilai;
  final IconData ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: const TextStyle(fontSize: 12.5)),
                const SizedBox(width: 3),
                Icon(ikon, size: 15, color: warna),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(rupiah(nilai),
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
