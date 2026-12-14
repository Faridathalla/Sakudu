import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_database.dart';
import 'screens/home_shell.dart';
import 'state/app_controller.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(AppDatabase())..muat();
  runApp(SakuduApp(controller: controller));
}

class SakuduApp extends StatelessWidget {
  const SakuduApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAKUDU',
      debugShowCheckedModeBanner: false,
      theme: temaSakudu(),
      scaffoldMessengerKey: kunciPesan,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomeShell(controller: controller),
    );
  }
}
