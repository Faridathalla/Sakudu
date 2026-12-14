import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../utils/format.dart';

Future<void> tampilkanSheet(BuildContext context, Widget isi) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Warna.kartu,
    builder: (_) => isi,
  );
}

class KerangkaSheet extends StatelessWidget {
  const KerangkaSheet({
    super.key,
    required this.judul,
    required this.anak,
    this.galat,
  });

  final String judul;
  final List<Widget> anak;
  final String? galat;

  @override
  Widget build(BuildContext context) {
    final papanKetik = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 22 + papanKetik),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(judul,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: 'Tutup',
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...anak,
          // Pesan salah diletakkan di bawah agar terlihat dekat tombol simpan.
          if (galat != null) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(galat!,
                  style: const TextStyle(
                      color: Warna.merah, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }
}

class _FormatRibuan extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var angka = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (angka.length > 12) angka = angka.substring(0, 12);
    final teks = angka.isEmpty ? '' : ribuan(int.parse(angka));
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}

class IsianRupiah extends StatelessWidget {
  const IsianRupiah({super.key, required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [_FormatRibuan()],
      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
      decoration: InputDecoration(labelText: label, prefixText: 'Rp '),
    );
  }
}
