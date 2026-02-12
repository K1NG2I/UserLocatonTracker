class User {
  final int id;
  final String username;
  final String aadhaarMasked;
  final int rankId;
  final bool isActive;
  final DateTime createdOn;
  final String createdBy;
  final DateTime updatedOn;
  final String updatedBy;

  User({
    required this.id,
    required this.username,
    required this.aadhaarMasked,
    required this.rankId,
    required this.isActive,
    required this.createdOn,
    required this.createdBy,
    required this.updatedOn,
    required this.updatedBy,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      aadhaarMasked: json['aadhaarMasked'] as String,
      rankId: json['rankId'] as int,
      isActive: json['isActive'] as bool,
      createdOn: DateTime.parse(json['createdOn'] as String),
      createdBy: json['createdBy'] as String,
      updatedOn: DateTime.parse(json['updatedOn'] as String),
      updatedBy: json['updatedBy'] as String,
    );
  }
}
