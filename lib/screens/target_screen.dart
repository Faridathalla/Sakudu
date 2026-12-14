import 'package:flutter/material.dart';

import '../models/target_tabungan.dart';
import '../sheets/sheet_setor.dart';
import '../sheets/sheet_target.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/kotak_putus.dart';

class TargetScreen extends StatelessWidget {
  const TargetScreen({
    super.key,
    required this.controller,
    required this.kembali,
  });

  final AppController controller;
  final VoidCallback kembali;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        KepalaHalaman(
          child: Row(
            children: [
              IconButton(
                onPressed: kembali,
                tooltip: 'Kembali ke Beranda',
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text('Target Saya',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              TextButton.icon(
                onPressed: () => bukaSheetTarget(context, controller),
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              for (final t in controller.target)
                Padding(
                  key: ValueKey(t.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _KartuTarget(controller: controller, target: t),
                ),
              KotakPutus(
                label: 'Tambah Target Baru',
                onTap: () => bukaSheetTarget(context, controller),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KartuTarget extends StatelessWidget {
  const _KartuTarget({required this.controller, required this.target});

  final AppController controller;
  final TargetTabungan target;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      onTap: () => bukaSheetTarget(context, controller, lama: target),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(target.nama,
                    style: const TextStyle(
                        fontSize: 16.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              if (target.tercapai)
                const Chip(
                  label: Text('Tercapai ✓'),
                  backgroundColor: Warna.hijauMuda,
                )
              else
                FilledButton.icon(
                  onPressed: () => bukaSheetSetor(context, controller, target),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Nabung'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 13),
              children: [
                const TextSpan(text: 'Terkumpul: '),
                TextSpan(
                    text: rupiah(target.terkumpul),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ' /\n${rupiah(target.target)}'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _BarProgres(persen: target.persen),
        ],
      ),
    );
  }
}

class _BarProgres extends StatelessWidget {
  const _BarProgres({required this.persen});

  final int persen;

  @override
  Widget build(BuildContext context) {
    final tanpaGerak = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: 'Progres $persen persen',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 20,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Warna.jalur),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: persen / 100),
                duration: tanpaGerak
                    ? Duration.zero
                    : const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, nilai, _) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: nilai,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Warna.kuningLogo,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                  ),
                ),
              ),
              Center(
                child: Text('$persen%',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                        fontSize: 11.5,
                        height: 1,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
