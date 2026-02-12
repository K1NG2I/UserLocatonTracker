class LoginLog {
  final int id;
  final int userId;
  final DateTime loggedInAt;
  final DateTime? loggedOutAt;
  final bool isLoggedIn;
  final DateTime createdOn;
  final String createdBy;
  final DateTime updatedOn;
  final String updatedBy;

  LoginLog({
    required this.id,
    required this.userId,
    required this.loggedInAt,
    required this.loggedOutAt,
    required this.isLoggedIn,
    required this.createdOn,
    required this.createdBy,
    required this.updatedOn,
    required this.updatedBy,
  });

  factory LoginLog.fromJson(Map<String, dynamic> json) {
    return LoginLog(
      id: json['id'] as int,
      userId: json['userId'] as int,
      loggedInAt: DateTime.parse(json['loggedInAt'] as String),
      loggedOutAt: json['loggedOutAt'] == null
          ? null
          : DateTime.parse(json['loggedOutAt'] as String),
      isLoggedIn: json['isLoggedIn'] as bool,
      createdOn: DateTime.parse(json['createdOn'] as String),
      createdBy: json['createdBy'] as String,
      updatedOn: DateTime.parse(json['updatedOn'] as String),
      updatedBy: json['updatedBy'] as String,
    );
  }
}
