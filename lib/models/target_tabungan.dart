class TargetTabungan {
  const TargetTabungan({
    this.id,
    required this.nama,
    required this.target,
    required this.terkumpul,
    required this.dibuatPada,
  });

  final int? id;
  final String nama;
  final int target;
  final int terkumpul;
  final int dibuatPada;

  bool get tercapai => terkumpul >= target;
  int get sisa => tercapai ? 0 : target - terkumpul;

  /// 0 sampai 100, dibulatkan ke bawah.
  int get persen => tercapai ? 100 : (terkumpul * 100) ~/ target;

  Map<String, Object?> keMap() => {
        if (id != null) 'id': id,
        'name': nama,
        'target': target,
        'saved': terkumpul,
        'created_at': dibuatPada,
      };

  factory TargetTabungan.dariMap(Map<String, Object?> m) => TargetTabungan(
        id: m['id'] as int,
        nama: m['name'] as String,
        target: m['target'] as int,
        terkumpul: m['saved'] as int,
        dibuatPada: m['created_at'] as int,
      );
}
