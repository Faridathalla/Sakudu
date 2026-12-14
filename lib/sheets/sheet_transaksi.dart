import 'package:flutter/material.dart';

import '../models/kategori.dart';
import '../models/transaksi.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'kerangka_sheet.dart';

Future<void> bukaSheetTransaksi(
  BuildContext context,
  AppController controller, {
  Transaksi? lama,
}) =>
    tampilkanSheet(
        context, _SheetTransaksi(controller: controller, lama: lama));

class _SheetTransaksi extends StatefulWidget {
  const _SheetTransaksi({required this.controller, this.lama});

  final AppController controller;
  final Transaksi? lama;

  @override
  State<_SheetTransaksi> createState() => _SheetTransaksiState();
}

class _SheetTransaksiState extends State<_SheetTransaksi> {
  late final TextEditingController _jumlah;
  late final TextEditingController _nama;
  late JenisTransaksi _jenis;
  late String _kategori;
  late DateTime _tanggal;
  String? _galat;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    final lama = widget.lama;
    _jumlah = TextEditingController(
        text: lama == null ? '' : ribuan(lama.jumlah));
    _nama = TextEditingController(text: lama?.nama ?? '');
    _jenis = lama?.jenis ?? JenisTransaksi.keluar;
    _kategori = lama?.kategori ?? kategoriKeluar.first.kode;
    _tanggal = lama?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _nama.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final pilihan = await showDatePicker(
      context: context,
      initialDate: _tanggal.isAfter(now) ? now : _tanggal,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (pilihan != null && mounted) setState(() => _tanggal = pilihan);
  }

  /// Menjalankan perubahan satu kali, lalu menutup sheet.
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
    final jumlah = bacaJumlah(_jumlah.text);
    if (jumlah <= 0) {
      setState(() => _galat = 'Isi jumlah lebih dari Rp 0.');
      return;
    }
    final namaKategori = daftarKategori(_jenis)
        .firstWhere((k) => k.kode == _kategori)
        .label;
    final nama = _nama.text.trim();
    final berhasil = await _jalankan(() => widget.controller.simpanTransaksi(
          Transaksi(
            id: widget.lama?.id,
            jenis: _jenis,
            jumlah: jumlah,
            nama: nama.isEmpty ? namaKategori : nama,
            kategori: _kategori,
            tanggal: _tanggal,
            dibuatPada: widget.lama?.dibuatPada ??
                DateTime.now().millisecondsSinceEpoch,
          ),
        ));
    if (berhasil) {
      tampilkanPesan(widget.lama == null
          ? 'Transaksi disimpan.'
          : 'Transaksi diperbarui.');
    }
  }

  Future<void> _hapus() async {
    final lama = widget.lama!;
    final controller = widget.controller;
    if (await _jalankan(() => controller.hapusTransaksi(lama))) {
      tampilkanPesan('Transaksi dihapus.',
          aksi: 'Urungkan',
          saatAksi: () => controller.simpanTransaksi(lama));
    }
  }

  @override
  Widget build(BuildContext context) {
    return KerangkaSheet(
      judul: widget.lama == null ? 'Tambah Transaksi' : 'Ubah Transaksi',
      galat: _galat,
      anak: [
        SegmentedButton<JenisTransaksi>(
          segments: const [
            ButtonSegment(
                value: JenisTransaksi.keluar, label: Text('Pengeluaran')),
            ButtonSegment(
                value: JenisTransaksi.masuk, label: Text('Pemasukan')),
          ],
          selected: {_jenis},
          showSelectedIcon: false,
          onSelectionChanged: (pilihan) => setState(() {
            _jenis = pilihan.first;
            _kategori = daftarKategori(_jenis).first.kode;
          }),
        ),
        const SizedBox(height: 14),
        IsianRupiah(controller: _jumlah, label: 'Jumlah'),
        const SizedBox(height: 12),
        TextField(
          controller: _nama,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Keterangan',
            hintText: 'Contoh: Makan siang',
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final k in daftarKategori(_jenis))
              ChoiceChip(
                label: Text(k.label),
                selected: _kategori == k.kode,
                onSelected: (_) => setState(() => _kategori = k.kode),
              ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _pilihTanggal,
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text('Tanggal: ${labelHari(_tanggal)}'),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _sibuk ? null : _simpan,
          child: Text(widget.lama == null
              ? 'Simpan transaksi'
              : 'Simpan perubahan'),
        ),
        if (widget.lama != null)
          TextButton(
            onPressed: _sibuk ? null : _hapus,
            style: TextButton.styleFrom(foregroundColor: Warna.merah),
            child: const Text('Hapus transaksi'),
          ),
      ],
    );
  }
}
