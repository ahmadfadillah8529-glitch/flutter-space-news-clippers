/// Model data untuk tabel missions (API Internal)
class MissionItem {
  final int id;
  final String category; // Kategori: Roket, Planet, Stasiun Luar Angkasa
  final String name;
  final String target;
  final String status;

  const MissionItem({
    required this.id,
    required this.category,
    required this.name,
    required this.target,
    required this.status,
  });

  factory MissionItem.fromJson(Map<String, dynamic> json) {
    return MissionItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse((json['id'] ?? '0').toString()) ?? 0,
      category: (json['category'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      target: (json['target'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
    );
  }
}