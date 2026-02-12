class LocationEntry {
  final int id;
  final int userId;
  final double latitude;
  final double longitude;
  final String? label;
  final double? accuracyMeters;
  final DateTime capturedOn;
  final DateTime createdOn;
  final String createdBy;
  final DateTime updatedOn;
  final String updatedBy;

  LocationEntry({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.accuracyMeters,
    required this.capturedOn,
    required this.createdOn,
    required this.createdBy,
    required this.updatedOn,
    required this.updatedBy,
  });

  factory LocationEntry.fromJson(Map<String, dynamic> json) {
    return LocationEntry(
      id: json['id'] as int,
      userId: json['userId'] as int,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      label: json['label'] as String?,
      accuracyMeters: json['accuracyMeters'] == null
          ? null
          : (json['accuracyMeters'] as num).toDouble(),
      capturedOn: DateTime.parse(json['capturedOn'] as String),
      createdOn: DateTime.parse(json['createdOn'] as String),
      createdBy: json['createdBy'] as String,
      updatedOn: DateTime.parse(json['updatedOn'] as String),
      updatedBy: json['updatedBy'] as String,
    );
  }
}
