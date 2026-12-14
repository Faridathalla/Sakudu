import '../utils/format.dart';

enum JenisTransaksi {
  masuk('in'),
  keluar('out');

  const JenisTransaksi(this.kode);
  final String kode;

  static JenisTransaksi dariKode(String kode) =>
      kode == 'in' ? JenisTransaksi.masuk : JenisTransaksi.keluar;
}

class Transaksi {
  const Transaksi({
    this.id,
    required this.jenis,
    required this.jumlah,
    required this.nama,
    required this.kategori,
    required this.tanggal,
    required this.dibuatPada,
  });

  final int? id;
  final JenisTransaksi jenis;
  final int jumlah;
  final String nama;
  final String kategori;
  final DateTime tanggal;
  final int dibuatPada;

  bool get pemasukan => jenis == JenisTransaksi.masuk;

  Map<String, Object?> keMap() => {
        if (id != null) 'id': id,
        'type': jenis.kode,
        'amount': jumlah,
        'name': nama,
        'category': kategori,
        'date': kunciTanggal(tanggal),
        'created_at': dibuatPada,
      };

  factory Transaksi.dariMap(Map<String, Object?> m) => Transaksi(
        id: m['id'] as int,
        jenis: JenisTransaksi.dariKode(m['type'] as String),
        jumlah: m['amount'] as int,
        nama: m['name'] as String,
        kategori: m['category'] as String,
        tanggal: DateTime.parse(m['date'] as String),
        dibuatPada: m['created_at'] as int,
      );
}
