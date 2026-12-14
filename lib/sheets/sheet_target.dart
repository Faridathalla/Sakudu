import 'package:flutter/material.dart';

import '../models/target_tabungan.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'kerangka_sheet.dart';

Future<void> bukaSheetTarget(
  BuildContext context,
  AppController controller, {
  TargetTabungan? lama,
}) =>
    tampilkanSheet(context, _SheetTarget(controller: controller, lama: lama));

class _SheetTarget extends StatefulWidget {
  const _SheetTarget({required this.controller, this.lama});

  final AppController controller;
  final TargetTabungan? lama;

  @override
  State<_SheetTarget> createState() => _SheetTargetState();
}

class _SheetTargetState extends State<_SheetTarget> {
  late final TextEditingController _nama;
  late final TextEditingController _target;
  late final TextEditingController _terkumpul;
  String? _galat;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    final lama = widget.lama;
    _nama = TextEditingController(text: lama?.nama ?? '');
    _target = TextEditingController(
        text: lama == null ? '' : ribuan(lama.target));
    _terkumpul = TextEditingController(
        text: lama == null ? '' : ribuan(lama.terkumpul));
  }

  @override
  void dispose() {
    _nama.dispose();
    _target.dispose();
    _terkumpul.dispose();
    super.dispose();
  }

  Future<bool> _jalankan(Future<void> Function() aksi) async {
    if (_sibuk) return false;
    setState(() => _sibuk = true);
    try {
      await aksi();
      if (mounted) Navigator.pop(context);
      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          _sibuk = false;
          _galat = 'Gagal menyimpan. Coba lagi.';
        });
      }
      return false;
    }
  }

  Future<void> _simpan() async {
    final nama = _nama.text.trim();
    final target = bacaJumlah(_target.text);
    if (nama.isEmpty) {
      setState(() => _galat = 'Isi nama target.');
      return;
    }
    if (target <= 0) {
      setState(() => _galat = 'Isi dana yang dibutuhkan.');
      return;
    }
    final berhasil = await _jalankan(() => widget.controller.simpanTarget(
          TargetTabungan(
            id: widget.lama?.id,
            nama: nama,
            target: target,
            terkumpul: bacaJumlah(_terkumpul.text),
            dibuatPada: widget.lama?.dibuatPada ??
                DateTime.now().millisecondsSinceEpoch,
          ),
        ));
    if (berhasil) {
      tampilkanPesan(
          widget.lama == null ? 'Target dibuat.' : 'Target diperbarui.');
    }
  }

  Future<void> _hapus() async {
    final lama = widget.lama!;
    final controller = widget.controller;
    if (await _jalankan(() => controller.hapusTarget(lama))) {
      tampilkanPesan('Target dihapus.',
          aksi: 'Urungkan', saatAksi: () => controller.simpanTarget(lama));
    }
  }

  @override
  Widget build(BuildContext context) {
    return KerangkaSheet(
      judul: widget.lama == null ? 'Target Baru' : 'Ubah Target',
      galat: _galat,
      anak: [
        TextField(
          controller: _nama,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Nama target',
            hintText: 'Contoh: Liburan ke Jogja',
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        IsianRupiah(controller: _target, label: 'Dana yang dibutuhkan'),
        const SizedBox(height: 12),
        IsianRupiah(controller: _terkumpul, label: 'Sudah terkumpul'),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _sibuk ? null : _simpan,
          child:
              Text(widget.lama == null ? 'Buat target' : 'Simpan perubahan'),
        ),
        if (widget.lama != null)
          TextButton(
            onPressed: _sibuk ? null : _hapus,
            style: TextButton.styleFrom(foregroundColor: Warna.merah),
            child: const Text('Hapus target'),
          ),
      ],
    );
  }
}
