import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/target_tabungan.dart';
import '../models/transaksi.dart';

/// Semua akses SQLite berada di kelas ini.
class AppDatabase {
  AppDatabase({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;

  static const int versi = 1;

  static const String sqlTransaksi = '''
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  type TEXT NOT NULL CHECK (type IN ('in', 'out')),
  amount INTEGER NOT NULL CHECK (amount > 0),
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  date TEXT NOT NULL,
  created_at INTEGER NOT NULL
)
''';

  static const String sqlTarget = '''
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  target INTEGER NOT NULL CHECK (target > 0),
  saved INTEGER NOT NULL DEFAULT 0 CHECK (saved >= 0),
  created_at INTEGER NOT NULL
)
''';

  static const String sqlPengaturan = '''
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
)
''';

  static const String sqlIndeks =
      'CREATE INDEX idx_transactions_date ON transactions (date)';

  static const String sqlSetor =
      'UPDATE goals SET saved = saved + ? WHERE id = ? AND saved + ? <= target';

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get database => _db ??= _buka();

  Future<Database> _buka() async {
    try {
      final factory = _factory ?? databaseFactory;
      final path =
          _path ?? p.join(await factory.getDatabasesPath(), 'sakudu.db');
      return await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(version: versi, onCreate: _buat),
      );
    } catch (_) {
      _db = null; // agar bisa dicoba lagi
      rethrow;
    }
  }

  Future<void> _buat(Database db, int version) async {
    await db.execute(sqlTransaksi);
    await db.execute(sqlTarget);
    await db.execute(sqlPengaturan);
    await db.execute(sqlIndeks);
  }

  Future<List<Transaksi>> ambilTransaksi() async {
    final db = await database;
    final rows = await db.query('transactions',
        orderBy: 'date DESC, created_at DESC, id DESC');
    return rows.map(Transaksi.dariMap).toList();
  }

  /// Menambah, memperbarui, atau memulihkan transaksi yang dihapus.
  Future<void> simpanTransaksi(Transaksi t) async {
    final db = await database;
    await db.insert('transactions', t.keMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> hapusTransaksi(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TargetTabungan>> ambilTarget() async {
    final db = await database;
    final rows = await db.query('goals', orderBy: 'created_at ASC, id ASC');
    return rows.map(TargetTabungan.dariMap).toList();
  }

  Future<void> simpanTarget(TargetTabungan t) async {
    final db = await database;
    await db.insert('goals', t.keMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> hapusTarget(int id) async {
    final db = await database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  /// Mengembalikan false jika setoran tidak valid atau melebihi target.
  Future<bool> setor(int idTarget, int jumlah) async {
    if (jumlah <= 0) return false;
    final db = await database;
    final berubah = await db.rawUpdate(sqlSetor, [jumlah, idTarget, jumlah]);
    return berubah == 1;
  }

  Future<Map<String, String>> ambilPengaturan() async {
    final db = await database;
    final rows = await db.query('settings');
    return {for (final r in rows) r['key'] as String: r['value'] as String};
  }

  Future<void> simpanProfil(String nama, int saldoAwal) async {
    final db = await database;
    await db.transaction((txn) async {
      await _aturNilai(txn, 'name', nama);
      await _aturNilai(txn, 'opening_balance', '$saldoAwal');
    });
  }

  Future<void> kosongkan() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions');
      await txn.delete('goals');
      await _aturNilai(txn, 'opening_balance', '0');
    });
  }

  Future<void> _aturNilai(DatabaseExecutor db, String key, String value) =>
      db.insert('settings', {'key': key, 'value': value},
          conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> tutup() async {
    final db = _db;
    _db = null;
    if (db != null) await (await db).close();
  }
}
