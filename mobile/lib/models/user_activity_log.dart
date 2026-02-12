class UserActivityLog {
  final int sourceId;
  final String eventType;
  final DateTime eventTime;
  final double? latitude;
  final double? longitude;
  final String? label;

  UserActivityLog({
    required this.sourceId,
    required this.eventType,
    required this.eventTime,
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  factory UserActivityLog.fromJson(Map<String, dynamic> json) {
    return UserActivityLog(
      sourceId: json['sourceId'] as int,
      eventType: json['eventType'] as String,
      eventTime: DateTime.parse(json['eventTime'] as String),
      latitude: json['latitude'] == null ? null : (json['latitude'] as num).toDouble(),
      longitude: json['longitude'] == null ? null : (json['longitude'] as num).toDouble(),
      label: json['label'] as String?,
    );
  }
}
