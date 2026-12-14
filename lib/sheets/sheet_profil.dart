import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'kerangka_sheet.dart';

Future<void> bukaSheetProfil(BuildContext context, AppController controller) =>
    tampilkanSheet(context, _SheetProfil(controller: controller));

class _SheetProfil extends StatefulWidget {
  const _SheetProfil({required this.controller});

  final AppController controller;

  @override
  State<_SheetProfil> createState() => _SheetProfilState();
}

class _SheetProfilState extends State<_SheetProfil> {
  late final TextEditingController _nama;
  late final TextEditingController _saldo;
  String? _galat;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.controller.nama);
    _saldo =
        TextEditingController(text: ribuan(widget.controller.saldoAwal));
  }

  @override
  void dispose() {
    _nama.dispose();
    _saldo.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_sibuk) return;
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      setState(() => _galat = 'Isi namamu.');
      return;
    }
    setState(() => _sibuk = true);
    try {
      await widget.controller.simpanProfil(nama, bacaJumlah(_saldo.text));
      if (!mounted) return;
      Navigator.pop(context);
      tampilkanPesan('Profil disimpan.');
    } catch (_) {
      if (mounted) {
        setState(() {
          _sibuk = false;
          _galat = 'Gagal menyimpan. Coba lagi.';
        });
      }
    }
  }

  Future<void> _kosongkan() async {
    final terhapus = await konfirmasiKosongkan(context, widget.controller);
    if (terhapus && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return KerangkaSheet(
      judul: 'Profil',
      galat: _galat,
      anak: [
        TextField(
          controller: _nama,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          decoration:
              const InputDecoration(labelText: 'Nama', counterText: ''),
        ),
        const SizedBox(height: 12),
        IsianRupiah(controller: _saldo, label: 'Saldo awal'),
        const SizedBox(height: 6),
        const Text(
          'Total Saldo = saldo awal + semua pemasukan − semua pengeluaran.\n'
          'Data disimpan di perangkat ini (SQLite).',
          style: TextStyle(fontSize: 12.5, color: Warna.redup),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _sibuk ? null : _simpan,
          child: const Text('Simpan profil'),
        ),
        TextButton(
          onPressed: _sibuk ? null : _kosongkan,
          style: TextButton.styleFrom(foregroundColor: Warna.merah),
          child: const Text('Hapus semua data'),
        ),
      ],
    );
  }
}
