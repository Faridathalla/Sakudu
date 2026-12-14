import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_controller.dart';
import '../theme.dart';

final GlobalKey<ScaffoldMessengerState> kunciPesan =
    GlobalKey<ScaffoldMessengerState>();

void tampilkanPesan(String teks, {String? aksi, VoidCallback? saatAksi}) {
  final messenger = kunciPesan.currentState;
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(teks),
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 5),
    action: aksi == null || saatAksi == null
        ? null
        : SnackBarAction(label: aksi, onPressed: saatAksi),
  ));
}

/// Header putih di bagian atas setiap layar.
class KepalaHalaman extends StatelessWidget {
  const KepalaHalaman({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Warna.kartu,
          border: Border(bottom: BorderSide(color: Warna.garis)),
        ),
        child: SafeArea(
          bottom: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Center(heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.kartu,
      elevation: 2,
      shadowColor: const Color(0x40282D19),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Mengembalikan true jika data benar-benar dihapus.
Future<bool> konfirmasiKosongkan(
    BuildContext context, AppController controller) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Mulai dari kosong?'),
      content: const Text(
          'Semua transaksi dan target akan dihapus. Saldo menjadi Rp 0. Tindakan ini tidak bisa '
          'diurungkan.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: Warna.merah),
          child: const Text('Hapus semua'),
        ),
      ],
    ),
  );
  if (setuju != true) return false;
  try {
    await controller.kosongkan();
    tampilkanPesan('Data dihapus. Atur saldo awal lewat profil.');
    return true;
  } catch (_) {
    tampilkanPesan('Data gagal dihapus. Coba lagi.');
    return false;
  }
}

class KotakKosong extends StatelessWidget {
  const KotakKosong(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Warna.redup)),
      ),
    );
  }
}
