class Rank {
  final int id;
  final String name;
  final int sortOrder;

  Rank({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  factory Rank.fromJson(Map<String, dynamic> json) {
    return Rank(
      id: json['id'] as int,
      name: json['name'] as String,
      sortOrder: json['sortOrder'] as int,
    );
  }
}
