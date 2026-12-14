import 'package:flutter/material.dart';

import '../sheets/sheet_transaksi.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'beranda_screen.dart';
import 'laporan_screen.dart';
import 'target_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Label "Hari ini" perlu diperbarui jika hari sudah berganti.
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  void _pindah(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.memuat || controller.galat != null) {
          return _LayarPembuka(controller: controller);
        }
        return PopScope(
          canPop: _tab == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _pindah(0);
          },
          child: Scaffold(
            body: IndexedStack(
              index: _tab,
              children: [
                BerandaScreen(controller: controller),
                TargetScreen(
                    controller: controller, kembali: () => _pindah(0)),
                LaporanScreen(controller: controller),
              ],
            ),
            floatingActionButton: _tab == 0
                ? FloatingActionButton(
                    onPressed: () => bukaSheetTransaksi(context, controller),
                    tooltip: 'Tambah transaksi',
                    backgroundColor: Warna.hijau,
                    foregroundColor: Colors.white,
                    shape: const CircleBorder(),
                    child: const Icon(Icons.add, size: 30),
                  )
                : null,
            bottomNavigationBar: _MenuBawah(aktif: _tab, pilih: _pindah),
          ),
        );
      },
    );
  }
}

class _LayarPembuka extends StatelessWidget {
  const _LayarPembuka({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo_full.png',
                  width: 200, semanticLabel: 'Logo SAKUDU'),
              const SizedBox(height: 28),
              if (controller.galat == null)
                const CircularProgressIndicator()
              else ...[
                const Text('Data belum bisa dibuka.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: controller.muat,
                  child: const Text('Coba lagi'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuBawah extends StatelessWidget {
  const _MenuBawah({required this.aktif, required this.pilih});

  final int aktif;
  final ValueChanged<int> pilih;

  @override
  Widget build(BuildContext context) {
    const menu = [
      ('Beranda', Icons.home_outlined, Icons.home),
      ('Target', Icons.track_changes_outlined, Icons.track_changes),
      ('Laporan', Icons.description_outlined, Icons.description),
    ];
    return Material(
      color: Warna.kartu,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Warna.garis)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < menu.length; i++)
                Expanded(
                  child: Semantics(
                    selected: aktif == i,
                    button: true,
                    child: InkWell(
                      onTap: () => pilih(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(aktif == i ? menu[i].$3 : menu[i].$2,
                                color: aktif == i ? Warna.hijau : Warna.redup),
                            Text(
                              menu[i].$1,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: aktif == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: aktif == i ? Warna.hijau : Warna.redup,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
