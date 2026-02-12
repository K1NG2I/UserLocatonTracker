class MapPoint {
  final int userId;
  final String username;
  final int rankId;
  final int rankSortOrder;
  final double latitude;
  final double longitude;
  final String? label;
  final double? accuracyMeters;
  final DateTime capturedOn;

  MapPoint({
    required this.userId,
    required this.username,
    required this.rankId,
    required this.rankSortOrder,
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.accuracyMeters,
    required this.capturedOn,
  });

  factory MapPoint.fromJson(Map<String, dynamic> json) {
    return MapPoint(
      userId: json['userId'] as int,
      username: json['username'] as String,
      rankId: json['rankId'] as int,
      rankSortOrder: json['rankSortOrder'] as int,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: json['label'] as String?,
      accuracyMeters: json['accuracyMeters'] == null
          ? null
          : (json['accuracyMeters'] as num).toDouble(),
      capturedOn: DateTime.parse(json['capturedOn'] as String),
    );
  }
}
