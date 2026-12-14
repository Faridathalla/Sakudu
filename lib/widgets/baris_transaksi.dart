import 'package:flutter/material.dart';

import '../models/kategori.dart';
import '../models/transaksi.dart';
import '../sheets/sheet_transaksi.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'common.dart';

class BarisTransaksi extends StatelessWidget {
  const BarisTransaksi({
    super.key,
    required this.controller,
    required this.transaksi,
  });

  final AppController controller;
  final Transaksi transaksi;

  @override
  Widget build(BuildContext context) {
    final masuk = transaksi.pemasukan;
    final warna = masuk ? Warna.hijau : Warna.merah;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Kartu(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: () => bukaSheetTransaksi(context, controller, lama: transaksi),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: masuk ? Warna.hijauMuda : Warna.merahMuda,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(ikonKategori(transaksi.kategori),
                  color: warna, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaksi.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  Text(labelHari(transaksi.tanggal),
                      style:
                          const TextStyle(fontSize: 12, color: Warna.redup)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '${masuk ? '+' : '-'}${rupiah(transaksi.jumlah)}',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: warna),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
