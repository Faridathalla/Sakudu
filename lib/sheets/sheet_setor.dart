import 'package:flutter/material.dart';

import '../models/target_tabungan.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'kerangka_sheet.dart';

Future<void> bukaSheetSetor(
  BuildContext context,
  AppController controller,
  TargetTabungan target,
) =>
    tampilkanSheet(
        context, _SheetSetor(controller: controller, target: target));

class _SheetSetor extends StatefulWidget {
  const _SheetSetor({required this.controller, required this.target});

  final AppController controller;
  final TargetTabungan target;

  @override
  State<_SheetSetor> createState() => _SheetSetorState();
}

class _SheetSetorState extends State<_SheetSetor> {
  final TextEditingController _jumlah = TextEditingController();
  String? _galat;
  bool _sibuk = false;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_sibuk) return;
    final jumlah = bacaJumlah(_jumlah.text);
    final sisa = widget.target.sisa;
    if (jumlah <= 0) {
      setState(() => _galat = 'Isi jumlah setoran.');
      return;
    }
    if (jumlah > sisa) {
      setState(() => _galat =
          'Maksimal ${rupiah(sisa)} agar tidak melebihi target.');
      return;
    }
    setState(() => _sibuk = true);
    try {
      final berhasil =
          await widget.controller.setor(widget.target.id!, jumlah);
      if (!mounted) return;
      if (!berhasil) {
        setState(() {
          _sibuk = false;
          _galat = 'Target sudah berubah. Tutup lalu coba lagi.';
        });
        return;
      }
      Navigator.pop(context);
      tampilkanPesan(jumlah == sisa
          ? 'Selamat, target tercapai!'
          : '${rupiah(jumlah)} ditabung.');
    } catch (_) {
      if (mounted) {
        setState(() {
          _sibuk = false;
          _galat = 'Gagal menyimpan. Coba lagi.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sisa = widget.target.sisa;
    return KerangkaSheet(
      judul: 'Nabung: ${widget.target.nama}',
      galat: _galat,
      anak: [
        Text(
          'Kurang ${rupiah(sisa)} lagi. Setoran hanya dicatat pada target, '
          'Total Saldo tidak berubah.',
          style: const TextStyle(color: Warna.redup),
        ),
        const SizedBox(height: 12),
        IsianRupiah(controller: _jumlah, label: 'Jumlah setoran'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final n in const [50000, 100000, 500000])
              if (n < sisa)
                ActionChip(
                  label: Text(rupiah(n)),
                  onPressed: () => _jumlah.text = ribuan(n),
                ),
            ActionChip(
              label: const Text('Lunasi sisa'),
              onPressed: () => _jumlah.text = ribuan(sisa),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _sibuk ? null : _simpan,
          child: const Text('Simpan setoran'),
        ),
      ],
    );
  }
}
