// Mengubah nama aplikasi di bawah ikon menjadi "SAKUDU".
// Jalankan setelah `flutter create`: dart run tool/atur_nama.dart
import 'dart:io';

void _ganti(String path, RegExp pola, String Function(Match) pengganti) {
  final file = File(path);
  if (!file.existsSync()) {
    stdout.writeln('Dilewati, tidak ada: $path');
    return;
  }
  final isi = file.readAsStringSync();
  if (!pola.hasMatch(isi)) {
    stdout.writeln('Pola tidak ditemukan, ubah manual: $path');
    return;
  }
  file.writeAsStringSync(isi.replaceFirstMapped(pola, pengganti));
  stdout.writeln('Diperbarui: $path');
}

void main() {
  _ganti(
    'android/app/src/main/AndroidManifest.xml',
    RegExp(r'android:label="[^"]*"'),
    (_) => 'android:label="SAKUDU"',
  );
  _ganti(
    'ios/Runner/Info.plist',
    RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
    (m) => '${m[1]}SAKUDU${m[2]}',
  );
}
