import 'package:flutter/material.dart';

import '../theme.dart';

/// Tombol besar bergaris putus-putus.
class KotakPutus extends StatelessWidget {
  const KotakPutus({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GarisPutus(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 124,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, color: Warna.hijau),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label,
                      style: const TextStyle(
                          color: Warna.hijau, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GarisPutus extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()
      ..color = Warna.hijau
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final jalur = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
    for (final bagian in jalur.computeMetrics()) {
      for (var d = 0.0; d < bagian.length; d += 11) {
        canvas.drawPath(bagian.extractPath(d, d + 6), cat);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
